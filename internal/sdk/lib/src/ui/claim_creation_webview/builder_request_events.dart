import 'dart:convert';

import '../../utils/sanitize.dart';

/// What caused a claim to start, matching the Builder API's
/// `request_claim_created.trigger` values.
enum ClaimTrigger {
  /// An intercepted network request matched a request declared in the
  /// provider recipe (`RequestMatcher.findMatch`).
  matchedRequest('MATCHED_REQUEST'),

  /// Provider script code called `window.Reclaim.requestClaim(claim)`
  /// directly, without a matched network request.
  providerScript('PROVIDER_SCRIPT'),

  /// A claimant manually triggered claim creation.
  manual('MANUAL');

  const ClaimTrigger(this.value);

  /// The literal string the Builder API contract expects for this trigger.
  final String value;
}

/// Computes the attempt number for one claim on request [requestId], given
/// [attemptCountByRequestId] — the attempts already recorded this
/// provider's session — and returns both the attempt number and the map to
/// store back.
///
/// Keyed by the same `requestHash` that `request_claim_created` and
/// `request_claim_completed` already report as `requestId`, so a retry of
/// the same request increments its own count while a different request
/// starts fresh at 1. A `null` or empty [requestId] can't be correlated
/// with a later completion event regardless of what count is reported, so
/// it always reports attempt 1 rather than accumulating in a shared bucket
/// that would misrepresent unrelated requests as retries of one another.
///
/// Callers own [attemptCountByRequestId] as part of state that is
/// constructed fresh per provider (see
/// `ClaimCreationControllerState.attemptCountByRequestId`), which is what
/// makes the count reset when a new provider starts rather than persisting
/// for the whole session.
({int attempt, Map<String, int> attemptCountByRequestId}) computeClaimAttempt(
  Map<String, int> attemptCountByRequestId,
  String? requestId,
) {
  if (requestId == null || requestId.isEmpty) {
    return (attempt: 1, attemptCountByRequestId: attemptCountByRequestId);
  }
  final attempt = (attemptCountByRequestId[requestId] ?? 0) + 1;
  return (attempt: attempt, attemptCountByRequestId: {...attemptCountByRequestId, requestId: attempt});
}

/// Builds the `request_claim_created` event payload for one claim start.
///
/// The reporting wrapper in `reclaim_inapp_sdk.dart` injects `providerId`,
/// `resolvedVersion`, and `ordinal` into every event, so this supplies only
/// request-scoped data. [attempt] comes from [computeClaimAttempt], run by
/// the caller against its own per-provider attempt state.
Map<String, dynamic> requestClaimCreatedEventData({
  required ClaimTrigger trigger,
  required String proofEngine,
  required int attempt,
  String? requestId,
}) {
  return <String, dynamic>{
    'requestId': ?requestId,
    'trigger': trigger.value,
    'proofEngine': proofEngine,
    'attempt': attempt,
  };
}

/// Builds the `request_claim_retrying` event payload for one request whose
/// previous attempt is known to have failed and is about to be retried.
///
/// [problem] is the bounded failure description for the attempt being
/// retried, shaped like `builderProblem` already produces for terminal
/// failures in `builder_verification.dart` — callers build it there and
/// pass the result in, so retry and terminal-failure events describe a
/// failed attempt the same way instead of duplicating that mapping here.
Map<String, dynamic> requestClaimRetryingEventData({
  required int attempt,
  required Map<String, dynamic> problem,
  String? requestId,
}) {
  return <String, dynamic>{'requestId': ?requestId, 'attempt': attempt, 'problem': problem};
}

/// Builds the `request_matched` event payload for one matched request.
///
/// `request_matched` isn't diagnostic-gated, so this carries no URL or
/// request body, only the fields the catalog marks safe to store as
/// plaintext.
Map<String, dynamic> requestMatchedEventData({required String httpMethod, String? requestId}) {
  return <String, dynamic>{'requestId': ?requestId, 'httpMethod': httpMethod};
}

/// The cap applied to a normal-mode `provider_script_log` message.
const maxNormalMessageLength = 2000;

/// The most `provider_script_log` events reported for one session.
///
/// Provider scripts are author-controlled, not claimant-controlled, and
/// `window.Reclaim.log` (or a page that triggers repeated `debugLogs`/
/// `errorLogs` callbacks) can be called from a loop. Each `provider_script_log`
/// emission is an awaited HTTP POST to Builder plus a stored event row, so an
/// unbounded provider script is a write-amplification vector against
/// Builder's event ingestion, not just a noisy log. Cap it instead of
/// trusting the script to behave.
const maxProviderScriptLogEventsPerSession = 50;

/// What a caller should do with the next `provider_script_log` call, given
/// how many have already been reported this session (including this one).
enum ProviderScriptLogAction {
  /// Report the event normally.
  report,

  /// The cap was just reached with this call: report one final event noting
  /// that, instead of the call's own payload, so the cutoff is visible rather
  /// than a silent gap in the event stream.
  reportCapReachedNotice,

  /// The cap was already reached by an earlier call: drop this one.
  drop,
}

/// Decides [ProviderScriptLogAction] for a `provider_script_log` call, given
/// [countSoFarIncludingThisOne] — the number of times the caller has been
/// asked to report one, this session, including the current call.
ProviderScriptLogAction decideProviderScriptLogAction(int countSoFarIncludingThisOne) {
  if (countSoFarIncludingThisOne <= maxProviderScriptLogEventsPerSession) {
    return ProviderScriptLogAction.report;
  }
  if (countSoFarIncludingThisOne == maxProviderScriptLogEventsPerSession + 1) {
    return ProviderScriptLogAction.reportCapReachedNotice;
  }
  return ProviderScriptLogAction.drop;
}

/// The message reported once, in place of the event that hit the cap, when
/// [decideProviderScriptLogAction] returns [ProviderScriptLogAction.reportCapReachedNotice].
String get providerScriptLogCapReachedMessage =>
    'provider_script_log cap of $maxProviderScriptLogEventsPerSession events reached for this session; '
    'further provider script logs are not reported.';

/// Builds the `provider_script_log` event payload for one provider script log
/// call (`window.Reclaim.log`, `debugLogs`, or `errorLogs`).
///
/// `provider_script_log` is always emitted; `diagnosticMode` only changes how
/// much of the message it carries:
/// - Normal mode: [sanitizeLogMessage] redacts both credentials and personal
///   data, and the result is capped at [maxNormalMessageLength].
/// - Diagnostic mode: the full, untruncated message, with [redactCredentials]
///   still applied — a provider script can log a claimant's personal data on
///   purpose (for example, to confirm which account is signed in), and
///   diagnostic mode exists to surface that.
Map<String, dynamic> providerScriptLogEventData({
  required String level,
  required String message,
  required bool diagnosticMode,
}) {
  final resolvedMessage = diagnosticMode
      ? redactCredentials(message)
      : sanitizeLogMessage(_truncate(message, maxNormalMessageLength));
  return <String, dynamic>{'level': level, 'message': resolvedMessage};
}

/// The claim request in [message], one `extractedData` handler argument, or
/// null when it is not one.
///
/// `window.Reclaim.requestClaim` and the legacy
/// `window.ReactNativeWebView.postMessage` shim both reach that handler as a
/// JSON object string, and a claim request always carries its target `url`.
/// The shim is visible to every script on the page, so a site's own
/// `ReactNativeWebView` messages (a consent banner's `{"event": ...}`
/// payloads, for example) arrive there too and are not claims.
Map<Object?, Object?>? claimRequestData(Object? message) {
  if (message is! String) return null;
  try {
    final data = json.decode(message);
    return data is Map && data['url'] is String && (data['url'] as String).isNotEmpty ? data : null;
  } on FormatException {
    return null;
  }
}

/// Builds the `request_claim_parameters_captured` event payload for one
/// captured set of claim parameters.
///
/// `request_claim_parameters_captured` is always emitted; `diagnosticMode`
/// only changes whether parameter values accompany their names:
/// - Normal mode: parameter names only, never their values.
/// - Diagnostic mode: names and values. A parameter whose name is
///   credential-shaped (`apiKey`, `password`, `authToken`, and so on) still
///   reports its value as redacted — credential redaction is unconditional,
///   not a diagnostics trade-off.
Map<String, dynamic> requestClaimParametersCapturedEventData({
  required Map<String, String> parameterValuesByName,
  required bool diagnosticMode,
}) {
  final parameterNames = parameterValuesByName.keys.toList()..sort();
  if (!diagnosticMode) {
    return <String, dynamic>{'parameterNames': parameterNames};
  }
  return <String, dynamic>{
    'parameterNames': parameterNames,
    'parameterValues': <String, String>{
      for (final name in parameterNames) name: _redactedParameterValue(name, parameterValuesByName[name]!),
    },
  };
}

/// Builds the `verification_page_ready` event payload.
///
/// [loadStartTime] is the instant the webview began the provider's initial
/// navigation — `ClaimCreationWebClientViewModel`'s first `onLoadStart`
/// signal from the browser engine itself, not the injected script's own
/// content-change detector. That signal is a genuine per-provider
/// navigation start, so pairing it with [pageReadyTime] (when the caller
/// observed `pageLoadComplete` decide to emit this event) produces an
/// honest `loadDurationMs`.
///
/// The resulting duration necessarily includes the injected script's
/// up-to-7-second debounce and "significant DOM change" heuristic: that
/// debounce is how "the page became usable" gets detected in the first
/// place, not padding measured from an unrelated earlier instant, so
/// including it is honest as long as it isn't hidden — which is why this
/// doc says so.
///
/// Returns no `loadDurationMs` when [loadStartTime] is `null` (the webview
/// never observed a real navigation start for this provider) rather than
/// measuring from an arbitrary earlier instant, since the catalog marks the
/// field conditional, not required.
Map<String, dynamic> pageReadyEventData({required DateTime? loadStartTime, required DateTime pageReadyTime}) {
  if (loadStartTime == null) return const <String, dynamic>{};
  return <String, dynamic>{'loadDurationMs': pageReadyTime.difference(loadStartTime).inMilliseconds};
}

/// Decides whether a `pageLoadComplete` callback should emit
/// `verification_page_ready`.
///
/// `verification_page_ready` is a per-provider milestone ("provider page
/// became usable") that must fire at most once per provider, on the first
/// page load observed after that provider starts. [hasAlreadyEmittedPageReadyForProvider]
/// is the caller's own per-provider tracking state; this returns `true` only
/// when nothing has been reported yet.
bool shouldEmitPageReady({required bool hasAlreadyEmittedPageReadyForProvider}) {
  return !hasAlreadyEmittedPageReadyForProvider;
}

String _truncate(String value, int maxLength) {
  return value.length <= maxLength ? value : value.substring(0, maxLength);
}

/// Redacts [value] when [name] is a credential-shaped key.
///
/// [redactCredentials] matches on `name=value` text, so the name is folded
/// back in before the check and stripped back out afterward — this keeps the
/// one credential pattern in `sanitize.dart` as the single source of truth
/// for which key names count as a credential, instead of duplicating that
/// list here.
String _redactedParameterValue(String name, String value) {
  final redacted = redactCredentials('$name=$value');
  final separatorIndex = redacted.indexOf('=');
  return separatorIndex == -1 ? redacted : redacted.substring(separatorIndex + 1);
}

/// One Builder event produced by [BuilderAuthFunnel], without the provider
/// fields (`providerId`, `resolvedVersion`, `ordinal`) that the reporting
/// wrapper in `reclaim_inapp_sdk.dart` adds to every event.
typedef BuilderAuthEvent = ({String event, Map<String, dynamic> data});

/// Decides which authentication funnel events one provider execution emits.
///
/// Mirrors the portal (`LiveView.tsx`) and Builder's own runner
/// (`verify/run.ts`): the provider script's `requiresUserInteraction(true)`
/// is the login-form signal (`auth_required`) and its
/// `reportUserLoggedIn()` is the signed-in assertion (`authenticated`).
///
/// On top of those script signals it applies the shared sign-in detection
/// rules: a stable (two equal consecutive) reading of the legacy login
/// detector ([onProbe]) and the first matched request ([onRequestMatched]).
/// Script signals keep priority: each event is emitted at most once per
/// challenge, whichever source gets there first.
///
/// One instance belongs to one provider execution (the handler manager that
/// owns it is created per provider), so each event is emitted once per
/// provider and a multi-provider session reports each provider separately.
/// The SDK does not observe credential submission, so `auth_submitted`,
/// `auth_challenge_*` and `auth_rejected` are never emitted, and
/// `attemptCount` is `0`, as in Builder's runner.
class BuilderAuthFunnel {
  var _authRequiredReported = false;
  var _gateNotDetectedReported = false;
  var _authenticatedReported = false;
  var _requestMatchedSeen = false;
  String? _lastProbe;
  var _probeStreak = 0;

  /// The provider script called `requiresUserInteraction([required])`.
  List<BuilderAuthEvent> onUserInteractionRequired(bool required) {
    if (!required || _authRequiredReported) return const [];
    return [_authRequired(detectionMethod: 'PROVIDER_SCRIPT', indicatorType: 'AUTH_FORM')];
  }

  /// The provider script called `reportUserLoggedIn()`.
  List<BuilderAuthEvent> onUserLoggedIn() {
    if (_authenticatedReported) return const [];
    final events = <BuilderAuthEvent>[];
    if (!_authRequiredReported && !_gateNotDetectedReported) {
      _gateNotDetectedReported = true;
      events.add((event: 'auth_gate_not_detected', data: <String, dynamic>{..._base}));
    }
    events.add(_authenticated(detectionMethod: 'PROVIDER_SCRIPT', indicatorType: 'PROVIDER_ASSERTION'));
    return events;
  }

  /// One reading of the legacy login detector: `url`, `element` or `none`.
  /// Anything else (e.g. `error`, a page that is still loading) is ignored.
  ///
  /// [hasPassword] says whether the page has an `input[type=password]`; it's
  /// only consulted when [reading] is `element`.
  List<BuilderAuthEvent> onProbe(String reading, {bool hasPassword = false}) {
    if (reading != 'url' && reading != 'element' && reading != 'none') return const [];
    _probeStreak = reading == _lastProbe ? _probeStreak + 1 : 1;
    _lastProbe = reading;
    if (_probeStreak < 2) return const [];
    if (reading == 'none') {
      if (!_authRequiredReported || _authenticatedReported) return const [];
      return [_authenticated(detectionMethod: 'DOM_INDICATOR', indicatorType: 'POST_AUTH_ROUTE')];
    }
    if (_authRequiredReported) return const [];
    final isUrl = reading == 'url';
    return [
      _authRequired(
        detectionMethod: isUrl ? 'URL_CHANGE' : 'DOM_INDICATOR',
        indicatorType: isUrl ? 'AUTH_REDIRECT' : (hasPassword ? 'PASSWORD_FIELD' : 'AUTH_FORM'),
      ),
    ];
  }

  /// A request matched one of the provider's recipe requests. Only the first
  /// one counts: the site served this user's data, so they're signed in.
  List<BuilderAuthEvent> onRequestMatched() {
    if (_requestMatchedSeen) return const [];
    _requestMatchedSeen = true;
    if (_authenticatedReported) return const [];
    return [_authenticated(detectionMethod: 'NETWORK', indicatorType: 'AUTHENTICATED_RESPONSE')];
  }

  BuilderAuthEvent _authRequired({required String detectionMethod, required String indicatorType}) {
    // A new login challenge after a confirmed sign-in retracts that
    // confirmation, so a later `authenticated` may be emitted again.
    _authenticatedReported = false;
    _authRequiredReported = true;
    return (
      event: 'auth_required',
      data: <String, dynamic>{..._base, 'detectionMethod': detectionMethod, 'indicatorType': indicatorType},
    );
  }

  BuilderAuthEvent _authenticated({required String detectionMethod, required String indicatorType}) {
    final event = (
      event: 'authenticated',
      data: <String, dynamic>{
        'detectionMethod': detectionMethod,
        'indicatorType': indicatorType,
        'authStateOrigin': _authRequiredReported ? 'COMPLETED_IN_SESSION' : 'PREEXISTING',
        'attemptCount': 0,
        'mfaObserved': false,
      },
    );
    _authenticatedReported = true;
    // The challenge that preceded this confirmation is consumed; a further
    // `auth_required` is a new one.
    _authRequiredReported = false;
    return event;
  }

  static const _base = <String, dynamic>{
    'authStep': 'PRIMARY',
    'authMethod': 'UNKNOWN',
    'detectionMethod': 'PROVIDER_SCRIPT',
  };
}

/// Accumulates in-page interaction counts into `user_interaction_summary`
/// windows.
///
/// The injected page script posts count deltas (never values, keys in
/// order, coordinates, or element details); [add] merges them and [flush]
/// closes the window. A window with no activity produces no event.
class InteractionSummaryWindow {
  InteractionSummaryWindow({DateTime Function()? now}) : _now = now ?? DateTime.now {
    _startedAt = _now();
  }

  final DateTime Function() _now;
  late DateTime _startedAt;
  var _clickCount = 0;
  var _scrollCount = 0;
  var _characterCount = 0;
  var _authSubmitCount = 0;
  var _specialKeyCounts = <String, int>{};
  var _wasHidden = false;

  /// Special keys the summary reports by name. Anything else is not counted.
  static const specialKeys = {'BACKSPACE', 'DELETE', 'ENTER', 'TAB', 'ESCAPE'};

  /// Merges one delta posted by the page. Malformed fields are ignored.
  void add(Map<Object?, Object?> delta) {
    _clickCount += _count(delta['clickCount']);
    _scrollCount += _count(delta['scrollCount']);
    _characterCount += _count(delta['characterCount']);
    _authSubmitCount += _count(delta['authSubmitCount']);
    if (delta['specialKeyCounts'] case final Map keys) {
      for (final entry in keys.entries) {
        final key = entry.key.toString().toUpperCase();
        final count = _count(entry.value);
        if (!specialKeys.contains(key) || count == 0) continue;
        _specialKeyCounts[key] = (_specialKeyCounts[key] ?? 0) + count;
      }
    }
  }

  /// Records that the client was hidden at some point in this window.
  void markHidden() => _wasHidden = true;

  bool get hasActivity =>
      _clickCount + _scrollCount + _characterCount + _authSubmitCount > 0 || _specialKeyCounts.isNotEmpty;

  /// Closes the window and starts the next one. Returns the
  /// `user_interaction_summary` payload, or null for a window with no
  /// activity.
  Map<String, dynamic>? flush({required bool isVisible}) {
    final endedAt = _now();
    final data = hasActivity
        ? <String, dynamic>{
            'windowStartedAt': _startedAt.toUtc().toIso8601String(),
            'windowEndedAt': endedAt.toUtc().toIso8601String(),
            'windowDurationMs': endedAt.difference(_startedAt).inMilliseconds,
            'clickCount': _clickCount,
            'scrollCount': _scrollCount,
            'characterCount': _characterCount,
            'specialKeyCounts': _specialKeyCounts,
            'authSubmitCount': _authSubmitCount,
            'wasVisible': isVisible && !_wasHidden,
          }
        : null;
    _startedAt = endedAt;
    _clickCount = 0;
    _scrollCount = 0;
    _characterCount = 0;
    _authSubmitCount = 0;
    _specialKeyCounts = <String, int>{};
    _wasHidden = !isVisible;
    return data;
  }

  static int _count(Object? value) => value is int && value > 0 ? value : 0;
}

/// Builds a `verification_client_visibility_*` payload for an app lifecycle
/// change. [duration] is how long the client was in the previous state.
Map<String, dynamic> appVisibilityEventData({required bool isVisible, required Duration duration}) {
  return <String, dynamic>{
    'visibilitySource': 'APP_LIFECYCLE',
    if (isVisible) 'hiddenDurationMs': duration.inMilliseconds else 'visibleDurationMs': duration.inMilliseconds,
  };
}
