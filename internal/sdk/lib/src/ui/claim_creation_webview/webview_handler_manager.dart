import 'dart:async';
import 'dart:convert';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:material_ui/material_ui.dart';

import '../../controller.dart';
import '../../data/app_events.dart';
import '../../data/http_request_log.dart';
import '../../data/manual_review.dart';
import '../../data/verification/request.dart' show BuilderVerificationExecution;
import '../../logging/data/log.dart';
import '../../logging/logging.dart';
import '../../services/session.dart';
import '../../utils/sanitize.dart';
import '../../widgets/ai_flow_coordinator_widget.dart';
import '../../widgets/claim_creation/claim_creation.dart';
import 'builder_request_events.dart';
import 'manual_review/manual_review.dart';
import 'view_model.dart';

/// Manages JavaScript handlers for InAppWebView instances.
/// This allows handlers to be registered on any webview controller (main or popup)
/// while routing events to the same underlying controllers and state.
class WebViewJSHandlerManager {
  final BuildContext context;
  final ManualReviewController manualReviewController;
  final VoidCallback onActivity;
  final Future<void> Function(List<dynamic>, InAppWebViewController) handleUserInteraction;
  final ValueChanged<List<dynamic>> onProofData;
  final ValueChanged<List<dynamic>> onExtractedData;
  final ValueChanged<String?> onAllowAppLinkRequest;
  final void Function(InAppWebViewController, String?) onUpdateUserAgent;

  WebViewJSHandlerManager({
    required this.context,
    required this.manualReviewController,
    required this.onActivity,
    required this.handleUserInteraction,
    required this.onAllowAppLinkRequest,
    required this.onProofData,
    required this.onExtractedData,
    required this.onUpdateUserAgent,
  });

  final logger = logging.child('WebViewJSHandlerManager');
  bool _hasReportedUserInteracted = false;
  bool _hasReportedUserTyped = false;
  bool _hasReportedPageReady = false;
  // One per provider execution: this manager is created per provider.
  final _authFunnel = BuilderAuthFunnel();
  int _providerScriptLogCount = 0;
  Timer? _signInProbeTimer;
  var _isProbingSignIn = false;
  var _isDisposed = false;
  final _interactionWindow = InteractionSummaryWindow();
  Timer? _interactionSummaryTimer;
  AppLifecycleListener? _appLifecycleListener;
  BuilderVerificationExecution? _telemetryExecution;
  var _isAppVisible = true;
  var _visibilityChangedAt = DateTime.now();

  /// How often `user_interaction_summary` windows close.
  static const interactionSummaryInterval = Duration(seconds: 30);

  /// How often the sign-in detector runs while a Builder provider executes.
  static const signInProbeInterval = Duration(milliseconds: 2500);

  /// Registers all JavaScript handlers on the given webview controller
  void registerHandlers(InAppWebViewController controller) {
    _registerPublicDataHandler(controller);
    _registerCanExpectManyClaimsHandler(controller);
    _registerReportProviderErrorHandler(controller);
    _registerRequestLogsHandler(controller);
    _registerCustomizeManualReviewMessageHandler(controller);
    _registerUserInteractionHandler(controller);
    _registerSessionEventHandler(controller);
    _registerDebugLogsHandler(controller);
    _registerProofDataHandler(controller);
    _registerExtractedDataHandler(controller);
    _registerErrorLogsHandler(controller);
    _registerLocationChangedHandler(controller);
    _registerPageLoadCompleteHandler(controller);
    _registerRequiresUserInteractionHandler(controller);
    _registerReportUserLoggedInHandler(controller);
    _registerSetAllowedAppLinksCallback(controller);
    _registerUpdateUserAgentCallback(controller);
    _registerInteractionCountsHandler(controller);
  }

  void _registerInteractionCountsHandler(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'interactionCounts',
      callback: (args) {
        try {
          final data = json.decode(_firstJsHandlerArg(args));
          if (data is Map) _interactionWindow.add(data);
        } catch (error, stackTrace) {
          logger.finest('Ignoring malformed interaction counts', error, stackTrace);
        }
      },
    );
  }

  void _registerPublicDataHandler(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'publicData',
      callback: (args) async {
        final log = logger.child('proof_generation_events');
        try {
          onActivity();
          final publicData = json.decode(args[0]);
          log.info('Received public data');
          final claimCreationController = ClaimCreationController.of(context, listen: false);
          claimCreationController.setPublicData(publicData);
        } catch (e, s) {
          log.severe('failed to update public data', e, s);
        }
      },
    );
  }

  void _registerCanExpectManyClaimsHandler(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'canExpectManyClaims',
      callback: (args) async {
        final log = logger.child('canExpectManyClaims');
        onActivity();
        log.info('received canExpectManyClaims, args: $args');
        final data = json.decode(args[0]);
        if (data is! Map) {
          log.severe('Received canExpectManyClaims is not a map', data);
          return;
        }
        final canExpectManyClaims = data['value'];
        if (canExpectManyClaims is! bool) {
          log.severe('Received canExpectManyClaims.value is not a boolean', data);
          return;
        }
        final claimCreationController = ClaimCreationController.of(context, listen: false);
        claimCreationController.canExpectManyClaims(canExpectManyClaims);
      },
    );
  }

  void _registerReportProviderErrorHandler(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'reportProviderError',
      callback: (args) async {
        final log = logger.child('reportProviderError');
        log.info('received provider error, args: $args');
        final errorMessage = json.decode(args[0]);
        if (errorMessage is! Map) {
          log.severe('Received error is not a map', errorMessage);
          return;
        }
        final claimCreationController = ClaimCreationController.of(context, listen: false);
        claimCreationController.setProviderError(errorMessage.cast<String, dynamic>());
      },
    );
  }

  void _registerRequestLogsHandler(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'requestLogs',
      callback: (args) async {
        final log = logger.child('request_logs');
        try {
          final requestData = json.decode(args[0]);
          final requestLog = RequestLog.fromJson(requestData);
          // INFO line is sanitized by `sanitizeLogMessage` on the upload pipeline
          // (see logging.dart) — query params carrying PII (`email=...`, `phone=...`)
          // are redacted there. Full URL kept verbatim at FINER for dev builds.
          if (logging.isDebugging) {
            log.finer('url=${requestLog.url} method=${requestLog.method}');
          } else {
            log.info('url=${sanitizeLogMessage(requestLog.url)} method=${requestLog.method}');
          }

          manualReviewController.addRequest(requestLog);
          // Stays diagnostic-gated, unlike the other Builder events this file
          // reports: this fires once per intercepted request (every script,
          // image, font, and XHR), so a multi-page login flow can produce
          // hundreds per session. Emitting it unconditionally would turn every
          // session into a firehose of awaited Builder event POSTs on the
          // interception path, not an analytics signal.
          await _reportBuilderEvent('network_request_observed', {
            'httpMethod': requestLog.method,
            'url': sanitizeLogMessage(requestLog.url),
          }, diagnosticsOnly: true);
          // push the request log to the ai flow coordinator service
          AIFlowCoordinatorWidget.pushEvent(NetworkRequestEvent(requestLog: requestLog));
        } catch (e, s) {
          logger.severe('Failed to add request log', e, s);
          logger.finer({'requestLogFailed': args});
        }
      },
    );
  }

  void _registerCustomizeManualReviewMessageHandler(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'customizeManualReviewMessage',
      callback: (args) async {
        final log = logger.child('manual_review_message');
        try {
          log.infoOrFinest(
            () => {'customizeManualReviewMessage': LogEntry.truncateLogString(args[0].toString())}.toString(),
            () => {'customizeManualReviewMessage': args[0]}.toString(),
          );
          onActivity();
          final data = ManualReviewActionData.fromString(args[0]);
          manualReviewController.onCustomizationFromJSHandler(data);
        } catch (e, s) {
          log.severe('Failed to set manual review action data', e, s);
        }
      },
    );
  }

  void _registerUserInteractionHandler(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'userInteraction',
      callback: (args) async => await handleUserInteraction(args, controller),
    );
  }

  void _registerSessionEventHandler(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'sessionEvent',
      callback: (args) async {
        final log = logger.child('session_event');
        try {
          final verification = VerificationController.readOf(context);
          final data = json.decode(args[0]);
          if (data is! Map) {
            log.warning('Ignoring malformed session event');
            return;
          }

          final statusName = data['status'];
          final metadata = data['metadata'];
          final status = switch (statusName) {
            'USER_INTERACTED' when !_hasReportedUserInteracted => SessionStatus.USER_INTERACTED,
            'USER_TYPED' when !_hasReportedUserTyped => SessionStatus.USER_TYPED,
            _ => null,
          };
          if (status == null) return;

          if (status == SessionStatus.USER_INTERACTED) {
            _hasReportedUserInteracted = true;
            await _reportBuilderEvent('user_interaction_started', {'interactionType': 'UNKNOWN'});
          } else {
            _hasReportedUserTyped = true;
            await _reportBuilderEvent('user_input_started', {'inputMethod': 'KEYBOARD'});
          }

          final session = await verification.sessionStartFuture;
          await ReclaimSession.updateSession(
            session.sessionInformation.sessionId,
            status,
            metadata: metadata is Map ? metadata.cast<String, dynamic>() : null,
          );
        } catch (error, stackTrace) {
          log.warning('Failed to report session event', error, stackTrace);
        }
      },
    );
  }

  static String _firstJsHandlerArg(dynamic args) {
    if (args is Iterable && args.isNotEmpty) return args.first.toString();
    return args.toString();
  }

  void _registerDebugLogsHandler(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'debugLogs',
      callback: (args) async {
        // Provider-injected JS can pass arbitrary payloads here (e.g. publicData,
        // optionalExtractedParams) that may contain end-user PII, and providers
        // can call this in a loop. Keep only a capped breadcrumb by default; the
        // full payload is worth its size only when troubleshooting is on.
        final l = logger.child('debug_logs');
        l.infoOrFinest(
          () =>
              '[window.Reclaim.log] (Needs troubleshooting mode): '
              '${LogEntry.truncateLogString(_firstJsHandlerArg(args))}',
          () => '[window.Reclaim.log] ${_firstJsHandlerArg(args)}',
        );
        await _reportProviderScriptLogEvent(level: 'info', message: _rawLogMessage(args));
      },
    );
  }

  void _registerProofDataHandler(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'proofData',
      callback: (args) async {
        onProofData(args);
      },
    );
  }

  void _registerExtractedDataHandler(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'extractedData',
      callback: (args) async {
        final first = args.isEmpty ? null : args.first;
        // `window.ReactNativeWebView.postMessage` is shimmed onto this handler
        // for legacy provider scripts, so the site's own scripts (consent
        // banners, analytics) can post here too. Only a claim request carries
        // a `url`; anything else is not a claim and is dropped.
        final claim = claimRequestData(first);
        if (first != 'onboarding:exit_webview' && claim == null) {
          logger.finest('Ignoring extractedData message that is not a claim request');
          return;
        }
        final parameterValuesByName = <String, String>{};
        for (final key in const ['extractedParams', 'witnessParameters']) {
          final values = claim?[key];
          if (values is Map) {
            values.forEach((name, value) {
              parameterValuesByName[name.toString()] = value.toString();
            });
          }
        }
        await _reportBuilderEvent(
          'request_claim_parameters_captured',
          requestClaimParametersCapturedEventData(
            parameterValuesByName: parameterValuesByName,
            diagnosticMode: _isDiagnosticMode,
          ),
        );
        onExtractedData(args);
      },
    );
  }

  void _registerErrorLogsHandler(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'errorLogs',
      callback: (args) async {
        logging
            .child('handleWebviewErrorLogs')
            .infoOrFinest(
              () => {'errorLogs.args': LogEntry.truncateLogString(args.toString())}.toString(),
              () => {'errorLogs.args': args}.toString(),
              level: Level.SEVERE,
            );
        await _reportProviderScriptLogEvent(level: 'error', message: _rawLogMessage(args));
      },
    );
  }

  void _registerLocationChangedHandler(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'locationChanged',
      callback: (args) async {
        final newUrl = args[0] as String;
        logger.info('Location changed to: $newUrl');
        // You can add additional handling here if needed
      },
    );
  }

  void _registerPageLoadCompleteHandler(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'pageLoadComplete',
      callback: (args) async {
        final data = json.decode(args[0]);
        final url = data['url'] as String;
        final dom = data['dom'] as String;
        final formData = data['formData'] as String;

        logger.info('Page load complete for URL: $url');
        // The injected script re-fires `pageLoadComplete` for every full-page
        // navigation within this provider's webview (a login page, a 2FA
        // step, a post-login redirect, ...), not only the first one, because
        // each navigation reinjects and restarts the content-change detector
        // that triggers this handler. `verification_page_ready` documents a
        // per-provider "page became usable" milestone, so only the first
        // load observed on this handler manager may report it. This manager
        // is created fresh per provider (a new claim-creation webview route
        // is pushed for each recipe in `startBuilderVerification`), so
        // `_hasReportedPageReady` is naturally scoped to one provider without
        // needing a separate reset hook, the same way
        // `_hasReportedUserInteracted` and `_hasReportedUserTyped` already
        // work above. A later navigation firing this again would place
        // `verification_page_ready` after the claimant has already started
        // interacting, which is incoherent for an event that means the page
        // just became usable.
        if (shouldEmitPageReady(hasAlreadyEmittedPageReadyForProvider: _hasReportedPageReady)) {
          _hasReportedPageReady = true;
          final loadStartTime = ClaimCreationWebClientViewModel.readOf(context).firstLoadStartTime;
          await _reportBuilderEvent(
            'verification_page_ready',
            pageReadyEventData(loadStartTime: loadStartTime, pageReadyTime: DateTime.now()),
          );
        }

        final pageLoadedEvent = PageLoadedEvent(url: url, renderedDom: dom, formData: formData);
        AIFlowCoordinatorWidget.pushEvent(pageLoadedEvent);
      },
    );
  }

  void _registerRequiresUserInteractionHandler(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'requiresUserInteraction',
      callback: (args) async {
        final log = logging.child('requiresUserInteraction');
        onActivity();
        final data = json.decode(args[0]);
        if (data is! Map) {
          log.severe('Received requiresUserInteraction is not a map', data);
          return;
        }
        final isUserInteractionRequired = data['value'];
        if (isUserInteractionRequired is! bool) {
          log.severe('Received requiresUserInteraction.value is not a boolean', data);
          return;
        }
        _requiresUserInteraction(isUserInteractionRequired);
        await _reportBuilderEvent(isUserInteractionRequired ? 'user_interaction_started' : 'user_interaction_summary', {
          'required': isUserInteractionRequired,
        });
        await _reportAuthEvents(_authFunnel.onUserInteractionRequired(isUserInteractionRequired));
      },
    );
  }

  void _registerReportUserLoggedInHandler(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'reportUserLoggedIn',
      callback: (args) async {
        onActivity();
        await _reportAuthEvents(_authFunnel.onUserLoggedIn());
      },
    );
  }

  /// Starts polling the legacy login detector on [controller] (the main
  /// webview) for this provider execution. Builder sessions only; a no-op
  /// otherwise. Stopped by [dispose].
  void startSignInDetection(InAppWebViewController controller) {
    if (_isDisposed || !_isBuilderExecution) return;
    _signInProbeTimer?.cancel();
    _signInProbeTimer = Timer.periodic(signInProbeInterval, (_) => unawaited(_probeSignIn(controller)));
    _startBuilderClientTelemetry();
  }

  /// Starts the interaction summary windows and app visibility reporting
  /// once per provider execution.
  void _startBuilderClientTelemetry() {
    if (_interactionSummaryTimer != null) return;
    _telemetryExecution = VerificationController.readOf(context).request.builderExecution;
    _interactionSummaryTimer = Timer.periodic(interactionSummaryInterval, (_) => unawaited(_flushInteractionSummary()));
    _visibilityChangedAt = DateTime.now();
    _appLifecycleListener = AppLifecycleListener(
      onHide: () => unawaited(_onAppVisibilityChanged(false)),
      onShow: () => unawaited(_onAppVisibilityChanged(true)),
    );
  }

  Future<void> _onAppVisibilityChanged(bool isVisible) async {
    if (_isDisposed || isVisible == _isAppVisible) return;
    final now = DateTime.now();
    final duration = now.difference(_visibilityChangedAt);
    _isAppVisible = isVisible;
    _visibilityChangedAt = now;
    if (!isVisible) _interactionWindow.markHidden();
    await _reportBuilderEvent(
      isVisible ? 'verification_client_visibility_shown' : 'verification_client_visibility_hidden',
      appVisibilityEventData(isVisible: isVisible, duration: duration),
    );
  }

  Future<void> _flushInteractionSummary() async {
    final summary = _interactionWindow.flush(isVisible: _isAppVisible);
    if (summary == null) return;
    await _reportBuilderEvent('user_interaction_summary', summary);
  }

  /// Probes right away (page load) and restarts the interval, so two probes
  /// are never closer than [signInProbeInterval].
  void probeSignInNow(InAppWebViewController controller, WebUri? uri) {
    if (_isDisposed || !_isBuilderExecution) return;
    if (uri == null || uri.toString().isEmpty || uri.toString() == 'about:blank') return;
    startSignInDetection(controller);
    unawaited(_probeSignIn(controller));
  }

  /// A request matched one of the provider's recipe requests.
  Future<void> onRequestMatched() => _reportAuthEvents(_authFunnel.onRequestMatched());

  /// Stops sign-in polling. Called when the provider execution ends.
  void dispose() {
    _isDisposed = true;
    _signInProbeTimer?.cancel();
    _signInProbeTimer = null;
    _appLifecycleListener?.dispose();
    _appLifecycleListener = null;
    if (_interactionSummaryTimer != null) {
      _interactionSummaryTimer!.cancel();
      _interactionSummaryTimer = null;
      // Close the last window. The route is being disposed, so report through
      // the execution captured when telemetry started instead of [context].
      final summary = _interactionWindow.flush(isVisible: _isAppVisible);
      if (summary != null) unawaited(_telemetryExecution?.reportEvent('user_interaction_summary', summary));
    }
  }

  bool get _isBuilderExecution => VerificationController.readOf(context).request.builderExecution != null;

  Future<void> _probeSignIn(InAppWebViewController controller) async {
    if (_isDisposed || _isProbingSignIn) return;
    _isProbingSignIn = true;
    try {
      final reading = await controller
          .evaluateJavascript(source: 'window.__maybeRequiresLoginInteraction()')
          .timeout(const Duration(seconds: 5));
      if (_isDisposed || reading is! String) return;
      var hasPassword = false;
      if (reading == 'element') {
        hasPassword =
            await controller.evaluateJavascript(source: "!!document.querySelector('input[type=password]')") == true;
      }
      if (_isDisposed) return;
      await _reportAuthEvents(_authFunnel.onProbe(reading, hasPassword: hasPassword));
    } catch (e, s) {
      // The page may be loading or navigating; the next probe retries.
      logger.finest('Sign-in probe failed', e, s);
    } finally {
      _isProbingSignIn = false;
    }
  }

  Future<void> _reportAuthEvents(List<BuilderAuthEvent> events) async {
    for (final event in events) {
      await _reportBuilderEvent(event.event, event.data);
    }
  }

  void _registerSetAllowedAppLinksCallback(InAppWebViewController controller) {
    final log = logger.child('_registerSetAllowedAppLinksCallback');
    controller.addJavaScriptHandler(
      handlerName: 'setAllowedAppLinks',
      callback: (args) async {
        try {
          log.finest({"args": args, 'tag': 'setAllowedAppLinks'});
          final data = json.decode(args[0]);
          if (data is! Map) {
            log.warning('Received setAllowedAppLinks is not a map', data);
            return;
          }
          final allowedAppLinks = data['value'];
          if (allowedAppLinks is String || allowedAppLinks == null) {
            onAllowAppLinkRequest(allowedAppLinks?.toString());
          } else {
            log.warning('Unexpected type of input: $allowedAppLinks');
          }
          onActivity();
        } catch (e, s) {
          log.severe('Failed', e, s);
        }
      },
    );
  }

  void _registerUpdateUserAgentCallback(InAppWebViewController controller) {
    final log = logger.child('_registerUpdateUserAgentCallback');
    controller.addJavaScriptHandler(
      handlerName: 'updateUserAgent',
      callback: (args) async {
        try {
          log.finest({"args": args, 'tag': 'updateUserAgent'});
          final data = json.decode(args[0]);
          if (data is! Map) {
            log.warning('Received updateUserAgent is not a map', data);
            return;
          }
          final userAgent = data['value'];
          if (userAgent is String || userAgent == null) {
            onUpdateUserAgent(controller, userAgent?.toString());
          } else {
            log.warning('Unexpected type of input: $userAgent');
          }
          onActivity();
        } catch (e, s) {
          log.severe('Failed', e, s);
        }
      },
    );
  }

  void _requiresUserInteraction(bool isUserInteractionRequired) {
    final claimCreationController = ClaimCreationController.of(context, listen: false);
    if (isUserInteractionRequired) {
      claimCreationController.value.delegate?.hideReview();
    } else {
      claimCreationController.value.delegate?.showReview();
    }
  }

  // Builder events other than `network_request_observed` are always emitted;
  // diagnostics only changes how much detail an individual event payload
  // carries (see `builder_request_events.dart`). `network_request_observed`
  // is the one exception still gated by `diagnosticsOnly`: it fires once per
  // intercepted request, so sending it unconditionally would flood Builder's
  // event ingestion.
  Future<void> _reportBuilderEvent(String event, Map<String, dynamic> eventData, {bool diagnosticsOnly = false}) async {
    final execution = VerificationController.readOf(context).request.builderExecution;
    if (execution == null || diagnosticsOnly && !execution.diagnosticMode) return;
    await execution.reportEvent(event, eventData);
  }

  bool get _isDiagnosticMode =>
      VerificationController.readOf(context).request.builderExecution?.diagnosticMode ?? false;

  /// Reports one `provider_script_log` call, subject to the per-session cap
  /// in `builder_request_events.dart`. A provider script (not the claimant)
  /// controls how often `window.Reclaim.log`, `debugLogs`, and `errorLogs`
  /// fire, so this counts every call across both handlers and stops
  /// reporting once the cap is hit, with one final notice instead of a
  /// silent cutoff.
  Future<void> _reportProviderScriptLogEvent({required String level, required String message}) async {
    _providerScriptLogCount++;
    final eventData = switch (decideProviderScriptLogAction(_providerScriptLogCount)) {
      ProviderScriptLogAction.report => providerScriptLogEventData(
        level: level,
        message: message,
        diagnosticMode: _isDiagnosticMode,
      ),
      ProviderScriptLogAction.reportCapReachedNotice => providerScriptLogEventData(
        level: 'info',
        message: providerScriptLogCapReachedMessage,
        diagnosticMode: _isDiagnosticMode,
      ),
      ProviderScriptLogAction.drop => null,
    };
    if (eventData != null) await _reportBuilderEvent('provider_script_log', eventData);
  }

  String _rawLogMessage(List<dynamic> args) {
    final value = args.isNotEmpty ? args.first : args;
    return value is String ? value : jsonEncode(value);
  }
}
