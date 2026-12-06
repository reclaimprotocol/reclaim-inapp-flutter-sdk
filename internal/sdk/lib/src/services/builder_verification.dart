import 'dart:async';
import 'dart:convert';
import 'dart:io' show IOException;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../attestor/data/attestor/auth.dart';
import '../constants.dart';
import '../data/app_info.dart';
import '../data/create_claim.dart';
import '../data/providers.dart';
import '../data/verification_mode.dart';
import '../exception/exception.dart';
import '../generated/builder_bridge_api/api.dart' as bridge_api;
import '../l10n/provider.dart';
import '../logging/logging.dart';
import '../overrides/builder_verification.dart';
import '../overrides/override.dart';
import '../repository/feature_flags.dart';
import '../utils/http/http.dart';
import 'builder_recipe_adapter.dart';
import 'session.dart' show registerBuilderSession, registeredBuilderSessionIds, unregisterBuilderSession;
import 'source/source.dart';

/// Collects the common, non-security-sensitive claimant snapshot used by all
/// mobile Builder Verification Clients.
Future<Map<String, dynamic>> collectBuilderClaimantDetails({
  required String claimantId,
  required String clientKind,
  BuildContext? context,
}) async {
  final view = context == null ? null : View.maybeOf(context);
  final physicalSize = view?.physicalSize;
  final size = logicalViewportSize(
    mediaQuerySize: context == null ? null : MediaQuery.maybeSizeOf(context),
    physicalSize: physicalSize,
    devicePixelRatio: view?.devicePixelRatio,
  );
  final orientation = size == null ? null : (size.width > size.height ? Orientation.landscape : Orientation.portrait);
  final shortestSide = size?.shortestSide;
  final packageInfo = await PackageInfo.fromPlatform();
  final sdkVersion = await getReclaimMainSdkVersionRaw();
  final operatorVersion = await getOperatorSdkVersionRaw();
  final device = <String, dynamic>{'id': claimantId, 'category': 'unknown'};
  final operatingSystem = <String, dynamic>{};
  final deviceInfo = DeviceInfoPlugin();

  if (defaultTargetPlatform == TargetPlatform.android) {
    final android = await deviceInfo.androidInfo;
    device.addAll({
      'manufacturer': android.manufacturer,
      'model': android.model,
      if (android.supportedAbis.isNotEmpty) 'architectures': android.supportedAbis,
      if (android.supportedAbis.isNotEmpty) 'architecture': android.supportedAbis.first,
      if (android.supported64BitAbis.isNotEmpty)
        'bitness': '64'
      else if (android.supported32BitAbis.isNotEmpty)
        'bitness': '32',
    });
    operatingSystem.addAll({'name': 'Android', 'version': android.version.release, 'sdkLevel': android.version.sdkInt});
  } else if (defaultTargetPlatform == TargetPlatform.iOS) {
    final ios = await deviceInfo.iosInfo;
    final architecture = ios.utsname.machine;
    device.addAll({
      'manufacturer': 'Apple',
      'model': ios.modelName,
      if (architecture.isNotEmpty) 'architecture': architecture,
      if (architecture.isNotEmpty) 'architectures': [architecture],
      if (architecture.isNotEmpty) 'bitness': architecture.contains('64') ? '64' : '32',
    });
    operatingSystem.addAll({'name': ios.systemName, 'version': ios.systemVersion});
  }

  if (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS) {
    device['formFactor'] = shortestSide == null ? 'mobile' : (shortestSide >= 600 ? 'tablet' : 'phone');
    final isTablet = shortestSide == null
        ? defaultTargetPlatform == TargetPlatform.iOS && device['model'].toString().contains('iPad')
        : shortestSide >= 600;
    device['category'] = isTablet ? 'tablet' : 'mobile';
  }
  final now = DateTime.now();
  operatingSystem.addAll({'timeZone': now.timeZoneName, 'timeZoneOffsetMinutes': now.timeZoneOffset.inMinutes});

  final details = <String, dynamic>{
    'claimantId': claimantId,
    'collectedAt': DateTime.now().toUtc().toIso8601String(),
    'apiClient': await getClientSource(),
    if (ReclaimLocalizationProvider.lastKnownLocale case final locale?) 'locale': locale.toLanguageTag(),
    'client': <String, dynamic>{
      'kind': clientKind,
      'sdk': {'name': 'reclaim-inapp-sdk', 'version': ?sdkVersion},
      'operatorSdk': {'name': 'reclaim-tee-operator-flutter', 'version': ?operatorVersion},
      'application': {
        'packageName': packageInfo.packageName,
        'version': packageInfo.version,
        'build': packageInfo.buildNumber,
      },
      'verificationClient': {'name': clientKind, 'version': packageInfo.version},
    },
    'device': device,
    if (operatingSystem.isNotEmpty) 'operatingSystem': operatingSystem,
  };

  if (orientation != null) device['orientation'] = orientation.name;
  if (size != null) {
    details['viewport'] = {'width': size.width.round(), 'height': size.height.round(), 'unit': 'logical-px'};
  }
  if (physicalSize != null && !physicalSize.isEmpty) {
    details['display'] = {
      'width': physicalSize.width.round(),
      'height': physicalSize.height.round(),
      'unit': 'physical-px',
    };
  }

  return details;
}

/// Resolves a Builder-served asset URL such as `/images/<id>` against the
/// Builder [baseUrl]. Absolute URLs are returned unchanged.
@visibleForTesting
String resolveBuilderAssetUrl(String url, Uri baseUrl) {
  final parsed = Uri.tryParse(url);
  if (parsed == null || parsed.hasScheme) return url;
  return baseUrl.resolveUri(parsed).toString();
}

/// The claimant's logical viewport, or null when it is not known yet.
///
/// An add-to-app host can collect details before its Flutter view has been
/// laid out, when `MediaQuery` still reports `Size.zero`; the view's physical
/// size is already known by then, so it is used instead. A zero size is never
/// reported as the viewport.
@visibleForTesting
Size? logicalViewportSize({Size? mediaQuerySize, Size? physicalSize, double? devicePixelRatio}) {
  if (mediaQuerySize != null && !mediaQuerySize.isEmpty) return mediaQuerySize;
  if (physicalSize == null || physicalSize.isEmpty || devicePixelRatio == null || devicePixelRatio <= 0) return null;
  return physicalSize / devicePixelRatio;
}

/// Client-produced Builder lifecycle events generated from the Builder OpenAPI
/// contract.
typedef BuilderVerificationEvent = bridge_api.VerificationEvent;

/// Chooses the canonical terminal event for a legacy SDK failure signal.
BuilderVerificationEvent builderFailureEvent(Object error) {
  if (error is ReclaimVerificationDismissedException) {
    return BuilderVerificationEvent.verificationCancelled;
  }
  if (error is ReclaimVerificationCancelledException) {
    return BuilderVerificationEvent.verificationCancelled;
  }
  if (error is ReclaimVerificationSkippedException) {
    return BuilderVerificationEvent.verificationRejected;
  }
  return BuilderVerificationEvent.verificationError;
}

/// Maps a legacy SDK failure to the Builder result status.
String builderFailureStatus(Object error) {
  if (error is ReclaimVerificationDismissedException || error is ReclaimVerificationCancelledException) {
    return 'cancelled';
  }
  return error is ReclaimVerificationSkippedException ? 'rejected' : 'error';
}

/// Whether a failure has a result body that can be submitted to Builder.
bool builderFailureHasResult(Object error) => true;

/// Creates the bounded, stable problem object used by failure events.
Map<String, dynamic> builderProblem(Object error) {
  final (reasonCode, title, retryable) = switch (error) {
    ReclaimVerificationDismissedException() => ('DISMISSED', 'Verification dismissed', false),
    ReclaimVerificationCancelledException() => ('USER_CANCELLED', 'Verification cancelled', false),
    ReclaimVerificationSkippedException() => ('VERIFICATION_SKIPPED', 'Verification rejected', false),
    ReclaimVerificationProviderScriptException() => ('PROVIDER_SCRIPT_REPORTED_ERROR', 'Provider script failed', false),
    ReclaimVerificationProviderFailedException() => ('PROOF_ENGINE_ERROR', 'Proof generation failed', true),
    BuilderTransportException() => ('DELIVERY_FAILED', 'Builder delivery failed', true),
    BuilderVerificationException(reasonCode: 'invalid-proof') => (
      'INVALID_PROOF',
      'Proof failed Builder verification',
      false,
    ),
    BuilderVerificationException(:final isTransient) => ('DELIVERY_FAILED', 'Builder delivery failed', isTransient),
    FormatException() => ('INVALID_REQUEST', 'Invalid verification request', false),
    _ => ('UNKNOWN_FAILURE', 'Verification failed', true),
  };
  return <String, dynamic>{
    'type':
        '${ReclaimBuilderVerificationOverride.defaultBaseUrl}/problems/${reasonCode.toLowerCase().replaceAll('_', '-')}',
    'title': title,
    'reasonCode': reasonCode,
    'retryable': retryable,
  };
}

/// Creates failure metadata without exposing dynamic exception text or secrets.
Map<String, dynamic> builderFailureEventData(Object error) {
  final data = <String, dynamic>{'problem': builderProblem(error)};
  if (builderFailureEvent(error) == BuilderVerificationEvent.verificationCancelled) {
    data['initiator'] = error is ReclaimVerificationDismissedException ? 'USER' : 'VERIFICATION_CLIENT';
    data['cancellationReason'] = error is ReclaimVerificationDismissedException ? 'DISMISSED' : 'USER_CANCELLED';
  }
  return data;
}

/// HTTP client for Builder's direct Verification Client endpoints.
///
/// Builder obtains callback keys and signs/encrypts the result. This keeps
/// Verification Client secrets out of a claimant device while the existing
/// mobile proof engine continues to create the attestor proof.
class BuilderVerificationClient {
  /// Creates a Builder client for [baseUrl].
  BuilderVerificationClient({required String baseUrl, required this.vcId, http.Client? httpClient})
    : baseUrl = _normaliseBaseUrl(baseUrl) {
    final apiClient = bridge_api.ApiClient(basePath: this.baseUrl.toString());
    apiClient.client = httpClient ?? ReclaimHttpClient();
    apiClient.addDefaultHeader('x-reclaim-vc-id', vcId);
    _api = bridge_api.VerificationClientsApi(apiClient);
  }

  /// Creates a client from an explicit Builder override.
  factory BuilderVerificationClient.fromOverride(ReclaimBuilderVerificationOverride override) {
    return BuilderVerificationClient(
      baseUrl: override.baseUrl,
      vcId: override.verificationClientId,
      httpClient: override.httpClient,
    );
  }

  /// Creates a client from the configured Builder override.
  ///
  /// Without an override, the client targets
  /// [ReclaimBuilderVerificationOverride.defaultBaseUrl] as the in-app SDK
  /// Verification Client
  /// ([ReclaimBuilderVerificationOverride.inAppSdkVerificationClientId]).
  factory BuilderVerificationClient.fromConfiguredOverride() {
    final override =
        ReclaimOverride.get<ReclaimBuilderVerificationOverride>() ?? const ReclaimBuilderVerificationOverride();
    return BuilderVerificationClient.fromOverride(override);
  }

  /// Origin of the Builder service.
  final Uri baseUrl;

  /// Registered Verification Client UUID, sent on every Builder request.
  final String vcId;

  late final bridge_api.VerificationClientsApi _api;

  /// Fetches the session, its context, and recipes in one Builder request.
  Future<Map<String, dynamic>> getBootstrap(String sessionId) async {
    return _callMap(() => _api.bootstrapVerificationClientWithHttpInfo(sessionId), 'Builder bootstrap response');
  }

  /// Reports a canonical Builder lifecycle event.
  Future<Map<String, dynamic>> reportEvent({
    required String sessionId,
    required BuilderVerificationEvent event,
    Map<String, dynamic>? eventData,
    DateTime? occurredAt,
  }) async {
    final request = _required(
      bridge_api.ReportEventRequest.fromJson(<String, dynamic>{
        'event': event.toJson(),
        'eventData': ?eventData,
        if (occurredAt != null) 'occurredAt': occurredAt.toUtc().toIso8601String(),
      }),
      'Builder event request',
    );
    final response = await _call(() => _api.reportVerificationEvent(sessionId, request));
    return _wireMap(_required(response, 'Builder event response'));
  }

  /// Reports a typed canonical Builder lifecycle event.
  Future<Map<String, dynamic>> reportCanonicalEvent({
    required String sessionId,
    required BuilderVerificationEvent event,
    Map<String, dynamic>? eventData,
    DateTime? occurredAt,
  }) {
    if (event == BuilderVerificationEvent.unknownDefaultOpenApi) {
      throw ArgumentError.value(event, 'event', 'Unknown Builder events cannot be reported');
    }
    return reportEvent(sessionId: sessionId, event: event, eventData: eventData, occurredAt: occurredAt);
  }

  /// Reports an event while treating analytics delivery as best effort.
  Future<bool> reportCanonicalEventBestEffort({
    required String sessionId,
    required BuilderVerificationEvent event,
    Map<String, dynamic>? eventData,
    DateTime? occurredAt,
  }) async {
    if (event == BuilderVerificationEvent.unknownDefaultOpenApi) return false;
    try {
      await reportCanonicalEvent(sessionId: sessionId, event: event, eventData: eventData, occurredAt: occurredAt);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Updates bounded claimant diagnostics for a session.
  Future<Map<String, dynamic>> patchClaimant({required String sessionId, required Map<String, dynamic> details}) async {
    final request = _required(bridge_api.ClaimantDetailsRequest.fromJson(details), 'Builder claimant request');
    return _callMap(() => _api.patchVerificationClaimantWithHttpInfo(sessionId, request), 'Builder claimant response');
  }

  /// Reports what only this client knows — the claimant it is serving — and
  /// reads back the session's feature configuration.
  ///
  /// The configuration bootstrap carries was resolved when the session was
  /// created, before any claimant existed, so a rule rolling out to a share of
  /// claimants could not have applied yet. This is where that gets decided.
  ///
  /// [clientVersion] is optional: Builder falls back to the `sdk/` token of the
  /// `reclaim-api-client` header. Both are first-write-wins. Pass it explicitly
  /// when the transport may not send that header, such as a host-supplied
  /// `httpClient`.
  Future<Map<String, dynamic>> resolveRuntimeConfig({
    required String sessionId,
    required String claimantClientId,
    String? clientVersion,
  }) async {
    final request = _required(
      bridge_api.ResolveVerificationRuntimeConfigRequest.fromJson(<String, dynamic>{
        'claimantClientId': claimantClientId,
        'clientVersion': ?clientVersion,
      }),
      'Builder runtime config request',
    );
    return _callMap(
      () => _api.resolveVerificationRuntimeConfigWithHttpInfo(sessionId, request),
      'Builder runtime config response',
    );
  }

  /// Gets the legacy attestor authorization needed to run a Builder recipe.
  ///
  /// This is intentionally scoped to the Builder session. It replaces the
  /// legacy session-management request only for `api=2` execution.
  Future<AttestorAuthenticationRequest?> getAttestorAuthentication(String sessionId) async {
    final response = await _call(() => _api.createVerificationAttestorAuth(sessionId));
    if (response == null || response.isEmpty) return null;
    final encoded = _decodeBase64Body(response);
    final decoded = json.decode(utf8.decode(base64.decode(encoded)));
    if (decoded is! Map) {
      throw const FormatException('Builder attestor authorization must decode to an object');
    }
    return AttestorAuthenticationRequest.fromJson(<String, dynamic>{
      for (final entry in decoded.entries) entry.key.toString(): entry.value,
    });
  }

  /// Submits raw legacy attestor proofs to Builder.
  ///
  /// Builder creates the outer result. Do not parse, rebuild, or
  /// locally verify a proof here: nested witness `claimAttestation` data is
  /// part of the legacy proof and must arrive unchanged.
  Future<Map<String, dynamic>> submitResult({
    required String sessionId,
    required String status,
    required List<Map<String, dynamic>> results,
    Map<String, dynamic>? problem,
  }) async {
    final resultStatus = bridge_api.SubmitVerificationClientResultRequestStatusEnum.fromJson(status);
    if (resultStatus == null ||
        resultStatus == bridge_api.SubmitVerificationClientResultRequestStatusEnum.unknownDefaultOpenApi) {
      throw ArgumentError.value(status, 'status', 'status must be success, rejected, error, or cancelled');
    }
    final request = _required(
      bridge_api.SubmitVerificationClientResultRequest.fromJson(<String, dynamic>{
        'status': status,
        'results': results,
        'problem': ?problem,
      }),
      'Builder result request',
    );
    final response = await _call(() => _api.submitVerificationClientResult(sessionId, request));
    return _wireMap(_required(response, 'Builder result response'));
  }

  Future<Map<String, dynamic>> _callMap(Future<http.Response> Function() request, String responseName) async {
    // Bootstrap and claimant response models include Builder schemas that the
    // current Dart generator cannot compile. Keep their dynamic payload at this
    // single boundary; no hand-maintained response type is introduced.
    final response = await _call(request);
    _requireSuccessfulResponse(response);
    return _wireMap(_required(json.decode(response.body), responseName));
  }

  void _requireSuccessfulResponse(http.Response response) {
    if (response.statusCode >= 400) {
      throw BuilderVerificationException(response.statusCode, response.body);
    }
  }

  Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on bridge_api.ApiException catch (error) {
      // The generated client reports a dropped connection as HTTP 400, which
      // would read as a permanent Builder rejection. Keep the two apart.
      final inner = error.innerException;
      if (inner is IOException || inner is http.ClientException || inner is TimeoutException) {
        throw BuilderTransportException(error.message ?? 'Builder connection failed');
      }
      throw BuilderVerificationException(error.code, error.message ?? 'Builder request failed');
    }
  }

  static T _required<T>(T? value, String name) {
    if (value == null) throw FormatException('$name was empty');
    return value;
  }

  static Map<String, dynamic> _wireMap(Object value) {
    final decoded = json.decode(json.encode(value));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Builder returned a non-object response');
    }
    return decoded;
  }

  String _decodeBase64Body(String body) {
    try {
      final decoded = json.decode(body);
      if (decoded is String) return decoded;
      if (decoded is Map) {
        final authorization = decoded['authorization'];
        if (authorization is String) return authorization;
      }
    } on FormatException {
      // Builder may return the legacy base64 value as plain text.
    }
    return body;
  }

  static Uri _normaliseBaseUrl(String value) {
    final parsed = Uri.tryParse(value);
    // A local Builder runs over plain HTTP, so debug builds accept localhost.
    // Release builds never do, and no build accepts any other non-HTTPS host.
    final isDebugLocalhost = kDebugMode && parsed != null && parsed.host == 'localhost';
    if (parsed == null || !parsed.hasAuthority || (parsed.scheme != 'https' && !isDebugLocalhost)) {
      throw ArgumentError.value(value, 'baseUrl', 'Builder baseUrl must be an HTTPS URL');
    }
    // The legacy Reclaim API is a different protocol behind a similar-looking
    // URL. Pointing a Builder client at it fails in confusing ways well after
    // setup, so reject it here rather than at the first request.
    if (parsed.host.toLowerCase() == 'api.reclaimprotocol.org') {
      throw ArgumentError.value(value, 'baseUrl', 'Builder baseUrl cannot use the legacy Reclaim API');
    }
    final path = parsed.path.endsWith('/') ? parsed.path.substring(0, parsed.path.length - 1) : parsed.path;
    return parsed.replace(path: path);
  }
}

/// A Builder session loaded directly with its resolved recipes.
class BuilderVerificationSession {
  static final _expiryTimers = <String, Timer>{};
  static final _activeExecutionCounts = <String, int>{};
  static const _activeExpiryRetryDelay = Duration(minutes: 5);

  /// Creates a loaded Builder session.
  const BuilderVerificationSession({
    required this.client,
    required this.sessionId,
    required this.session,
    required this.recipes,
    required this.claimantClientId,
    this.appInfo,
    this.diagnosticMode = false,
  });

  /// Loads the Builder session and recipes, records startup events, and updates
  /// claimant details through Builder.
  ///
  /// Order: bootstrap, `verification_client_opened`, optional diagnostics event,
  /// claimant patch, runtime config refresh, then `verification_client_ready`.
  ///
  /// [clientVersion] defaults to the SDK package version. Builder uses it for
  /// version-targeting rules. It is first-write-wins and self-asserted.
  static Future<BuilderVerificationSession> load({
    required BuilderVerificationClient client,
    required String sessionId,
    required String claimantClientId,
    Map<String, dynamic>? claimantDetails,
    String? clientVersion,
    bool diagnosticMode = false,
  }) async {
    final bootstrap = await client.getBootstrap(sessionId);
    final session = _asMap(bootstrap['session'], 'Builder bootstrap session');
    // Sent beside the session rather than inside it: the session payload is
    // also what consumers and org dashboards read, while this is Verification
    // Client input.
    var runtimeConfig = _asMapOrEmpty(bootstrap['runtimeConfig'], 'Builder runtime config');
    final recipesValue = bootstrap['recipes'];
    if (recipesValue is! List) {
      throw const FormatException('Builder bootstrap did not contain recipes');
    }
    await client.reportCanonicalEventBestEffort(
      sessionId: sessionId,
      event: BuilderVerificationEvent.verificationClientOpened,
      eventData: <String, dynamic>{'claimantClientId': claimantClientId},
    );
    if (diagnosticMode) {
      await client.reportCanonicalEventBestEffort(
        sessionId: sessionId,
        event: BuilderVerificationEvent.verificationDiagnosticsModeChanged,
        eventData: const <String, dynamic>{
          'previousMode': 'STANDARD',
          'mode': 'SENSITIVE',
          'sensitiveDataLevel': 'PERSONAL_DATA',
          'scopes': <String>['ATTESTOR_LOGS', 'STACKTRACES'],
          'authorizationReason': 'CLIENT_DEBUGGING',
          'source': 'launch_url',
        },
      );
    }
    try {
      final details = <String, dynamic>{
        'claimantClientId': claimantClientId,
        'claimantId': claimantClientId,
        ...?claimantDetails,
      };
      final clientDetails = _asMapOrEmpty(details['client'], 'Builder claimant client');
      final verificationClient = _asMapOrEmpty(
        clientDetails['verificationClient'],
        'Builder claimant verification client',
      );
      verificationClient['id'] = session['verificationClientId'];
      clientDetails['verificationClient'] = verificationClient;
      details['client'] = clientDetails;
      await client.patchClaimant(sessionId: sessionId, details: details);
    } catch (_) {
      await client.reportCanonicalEventBestEffort(
        sessionId: sessionId,
        event: BuilderVerificationEvent.verificationClientWarning,
        eventData: const <String, dynamic>{'warningCode': 'TELEMETRY_DEGRADED', 'detail': 'CLAIMANT_PATCH_FAILED'},
      );
    }
    // Builder derives operatingSystem from the claimant details, so resolving
    // before the patch would freeze a config without OS rules. If the patch
    // failed, resolving still binds the claimant for rollout rules. If this
    // fails, bootstrap's config stays: a stale flag beats a verification that
    // cannot start.
    try {
      runtimeConfig = await client.resolveRuntimeConfig(
        sessionId: sessionId,
        claimantClientId: claimantClientId,
        clientVersion: _boundedClientVersion(clientVersion ?? await getReclaimMainSdkVersionRaw()),
      );
    } catch (e, s) {
      logging.child('BuilderVerification').info('Builder runtime config refresh failed', e, s);
    }
    await client.reportCanonicalEventBestEffort(
      sessionId: sessionId,
      event: BuilderVerificationEvent.verificationClientReady,
    );
    FeatureFlagRepository().registerBuilderRuntimeConfig(
      sessionId,
      _asMapOrEmpty(runtimeConfig['values'], 'Builder runtime config values'),
      providerValues: _asMapOrEmpty(runtimeConfig['providerValues'], 'Builder runtime config provider values'),
    );
    registerBuilderSession(sessionId);
    _scheduleExpiry(sessionId, session['expiresAt']);
    return BuilderVerificationSession(
      client: client,
      sessionId: sessionId,
      session: session,
      recipes: [
        for (final recipe in recipesValue) _withAbsoluteProviderLogo(_asMap(recipe, 'Builder recipe'), client.baseUrl),
      ],
      claimantClientId: claimantClientId,
      appInfo:
          _applicationInfo(bootstrap, session, client.baseUrl) ??
          const AppInfo(appName: '', appImage: '', isRecurring: false),
      diagnosticMode: diagnosticMode,
    );
  }

  /// Direct Builder API transport used by this session.
  final BuilderVerificationClient client;

  /// Builder session identifier from the Builder link.
  final String sessionId;

  /// Session metadata, including consumer context when supplied by Builder.
  final Map<String, dynamic> session;

  /// Resolved recipes in Builder-provided execution order.
  final List<Map<String, dynamic>> recipes;

  /// Per-installation claimant identifier.
  final String claimantClientId;

  /// Organization branding from `session.application`, when supplied.
  final AppInfo? appInfo;

  /// Whether this Builder session explicitly enabled diagnostic events.
  ///
  /// This is scoped to the session and never changes process-wide logging.
  final bool diagnosticMode;

  /// Consumer context supplied when the Builder session was created.
  Map<String, dynamic> get context => _asMapOrEmpty(session['context'], 'Builder session context');

  /// Immutable organization theme selected when the session was created.
  Map<String, dynamic>? get theme {
    final value = session['theme'];
    return value is Map
        ? <String, dynamic>{for (final entry in value.entries) entry.key.toString(): entry.value}
        : null;
  }

  /// Exact JSON written into the attestor-signed legacy proof context.
  String get contextString => jsonEncode(context);

  /// Returns template parameters for a resolved Builder [recipe].
  ///
  /// Recipe `scriptParamValues` and [explicitParameters] take precedence,
  /// including empty values.
  ///
  /// A session context value becomes a parameter only when the recipe actually
  /// references it, under `context.<key>` first, `context_<key>` second, and
  /// bare `<key>` last. Context the recipe never names is left out: parameters
  /// are signed into `claimData.parameters`, so adding an unreferenced value
  /// would disclose it in the proof and make Builder proofs diverge from every
  /// legacy shape, which carry only the recipe's own named parameters. The
  /// session context still reaches the attestor in full through
  /// [contextString], which is what session binding reads.
  Map<String, String> templateParameters({
    required Map<String, dynamic> recipe,
    Map<String, String> explicitParameters = const {},
  }) {
    final parameters = <String, String>{..._scriptParameters(recipe), ...explicitParameters};
    final variables = _recipeTemplateVariables(recipe);
    for (final entry in context.entries) {
      final value = entry.value;
      if (value is! String && value is! num && value is! bool) continue;
      final stringValue = value.toString();
      final contextKey = 'context.${entry.key}';
      if (variables.contains(contextKey)) {
        parameters.putIfAbsent(contextKey, () => stringValue);
        continue;
      }
      // Session plumbing never takes a bare or underscore spelling, where it
      // could collide with a recipe's own parameter of the same name.
      if (entry.key == 'reclaimSessionId' || entry.key == 'attestationNonce') {
        continue;
      }
      final underscoreKey = 'context_${entry.key}';
      if (variables.contains(underscoreKey)) {
        parameters.putIfAbsent(underscoreKey, () => stringValue);
      } else if (variables.contains(entry.key)) {
        parameters.putIfAbsent(entry.key, () => stringValue);
      }
    }
    return parameters;
  }

  /// Organization verification address used by the legacy proof engine.
  ///
  /// A TEE-bound Builder session carries it inside attestationNonceData. The
  /// older top-level fields remain fallbacks for legacy compatibility.
  String get applicationId {
    final nonceData = context['attestationNonceData'];
    final nonceApplicationId = nonceData is Map ? nonceData['applicationId'] : null;
    final value = nonceApplicationId ?? session['applicationId'] ?? session['appId'];
    return value is String && value.isNotEmpty ? value : 'builder';
  }

  /// Converts structured recipes for the existing legacy mobile proof engine.
  List<HttpProvider> toLegacyCompatibleProviders() {
    return BuilderRecipeAdapter.toHttpProviders(
      recipes,
      templateParametersForRecipe: (recipe) => templateParameters(recipe: recipe),
    );
  }

  /// Reports a non-terminal lifecycle event.
  Future<Map<String, dynamic>> reportEvent(BuilderVerificationEvent event, {Map<String, dynamic>? eventData}) {
    return client.reportEvent(sessionId: sessionId, event: event, eventData: eventData);
  }

  /// Reports a typed canonical lifecycle event without affecting verification
  /// when the analytics transport is unavailable.
  Future<bool> reportCanonicalEventBestEffort(BuilderVerificationEvent event, {Map<String, dynamic>? eventData}) {
    return client.reportCanonicalEventBestEffort(sessionId: sessionId, event: event, eventData: eventData);
  }

  /// Submits the terminal execution outcome directly to Builder.
  ///
  /// Builder makes the terminal outcome durable before this completes.
  ///
  /// Runtime flags and legacy-transport suppression are cleared only after
  /// that durable result storage succeeds, so retries retain Builder context.
  ///
  /// Reports `verification_result_submitting` before the attempt and
  /// `verification_result_submission_failed` when it throws. Both reports go
  /// through [reportCanonicalEventBestEffort], which never throws, so a
  /// telemetry outage cannot turn this submission's own success or failure
  /// into something else, and the original error always reaches the caller
  /// unchanged. [attempt] should be the caller's real one-based attempt
  /// number; a caller that retries and always reports `1` hides genuinely
  /// repeated submissions from analytics.
  ///
  /// `verification_result_submitting` also carries `expectedProviderCount`,
  /// `completedProviderCount`, `expectedRequestCount`, `completedRequestCount`,
  /// and `completedProofCount`, derived from this session's [recipes] and the
  /// [results] being submitted. A caller cannot override them: two hosts used
  /// to compute this comparison themselves and drifted, and it is what tells
  /// a session that submitted PARTIAL results (fewer completed than expected)
  /// apart from one that genuinely finished. The failure event omits these
  /// counts; a failed attempt didn't reach Builder's result storage, so the
  /// counts describe an attempt that never happened rather than a partial one.
  Future<Map<String, dynamic>> submitResult({
    required String status,
    required List<Map<String, dynamic>> results,
    Map<String, dynamic>? problem,
    int attempt = 1,
  }) async {
    beginExecution();
    try {
      await reportCanonicalEventBestEffort(
        BuilderVerificationEvent.verificationResultSubmitting,
        eventData: <String, dynamic>{..._derivedSubmissionCounts(results), 'attempt': attempt},
      );
      final response = await client.submitResult(
        sessionId: sessionId,
        status: status,
        results: results,
        problem: problem,
      );
      _complete(sessionId);
      return response;
    } catch (error) {
      await reportCanonicalEventBestEffort(
        BuilderVerificationEvent.verificationResultSubmissionFailed,
        eventData: <String, dynamic>{
          'attempt': attempt,
          'retryable': _isTransientSubmissionFailure(error),
          'problem': builderProblem(error),
        },
      );
      rethrow;
    } finally {
      endExecution();
    }
  }

  /// Derives the expected-vs-completed telemetry for [submitResult].
  ///
  /// `expectedProviderCount`/`expectedRequestCount` come from [recipes], the
  /// server-resolved plan for this session; `completedProviderCount` counts
  /// the provider results actually being submitted, and
  /// `completedRequestCount`/`completedProofCount` count their proof entries
  /// (one submitted proof per completed request, so the two agree). A count
  /// lower than its expected counterpart is the signal that this session is
  /// submitting a PARTIAL result.
  ///
  /// This is telemetry for an event that is itself best-effort, so a shape
  /// this doesn't recognize must degrade to a `0` count rather than throw and
  /// fail the verification over an event payload; the outer `try` is a
  /// belt-and-braces backstop over the type-safe reads below.
  Map<String, dynamic> _derivedSubmissionCounts(List<Map<String, dynamic>> results) {
    try {
      var expectedRequestCount = 0;
      for (final recipe in recipes) {
        final requests = recipe['requests'];
        if (requests is Iterable) expectedRequestCount += requests.length;
      }
      var completedRequestCount = 0;
      for (final result in results) {
        final requests = result['requests'];
        if (requests is Iterable) completedRequestCount += requests.length;
      }
      return <String, dynamic>{
        'expectedProviderCount': recipes.length,
        'completedProviderCount': results.length,
        'expectedRequestCount': expectedRequestCount,
        'completedRequestCount': completedRequestCount,
        'completedProofCount': completedRequestCount,
      };
    } catch (_) {
      return const <String, dynamic>{};
    }
  }

  /// Retries the identical terminal result for transient Builder failures.
  ///
  /// The session remains registered between attempts, so a retry cannot fall
  /// back to legacy lifecycle or callback transports. Each attempt reports its
  /// own real attempt number through [submitResult], so a Builder analyst can
  /// tell a single try from a retried one.
  ///
  /// A 422 `invalid-proof` response is terminal and never retried: Builder
  /// already stored an error result for the session.
  Future<Map<String, dynamic>> submitResultWithRetry({
    required String status,
    required List<Map<String, dynamic>> results,
    Map<String, dynamic>? problem,
    int maxAttempts = 3,
    Duration retryDelay = const Duration(milliseconds: 250),
  }) async {
    if (maxAttempts < 1) {
      throw ArgumentError.value(maxAttempts, 'maxAttempts', 'must be at least one');
    }
    beginExecution();
    try {
      for (var attempt = 1; attempt <= maxAttempts; attempt++) {
        try {
          return await submitResult(status: status, results: results, problem: problem, attempt: attempt);
        } catch (error) {
          if (attempt == maxAttempts || !_isTransientSubmissionFailure(error)) {
            rethrow;
          }
          await Future<void>.delayed(retryDelay * attempt);
        }
      }
      throw StateError('Builder result retry attempts were exhausted');
    } finally {
      endExecution();
    }
  }

  /// Releases local Builder-only state when this run is abandoned.
  ///
  /// A failed [submitResult] intentionally leaves the session active so a
  /// caller can retry. Owned app and module flows call this only when they are
  /// returning control to the claimant; an expiry timer provides a final bound
  /// for sessions that are abandoned without that handoff.
  void dispose() {
    _complete(sessionId);
  }

  /// Releases the local Builder state of every session, optionally keeping
  /// [except].
  ///
  /// A new session id must never inherit anything from an earlier one, whether
  /// that one is still pending, failed to store its result, or finished. Call
  /// this only after the earlier run has stopped executing: a disposed session
  /// is no longer a Builder session, so a run still using it would fall back to
  /// the legacy transports.
  static void disposeAll({String? except}) {
    final ids = {..._expiryTimers.keys, ..._activeExecutionCounts.keys, ...registeredBuilderSessionIds()};
    for (final id in ids) {
      if (id != except) _complete(id);
    }
  }

  /// Marks the proof engine as using this session's Builder-only state.
  void beginExecution() {
    _activeExecutionCounts.update(sessionId, (count) => count + 1, ifAbsent: () => 1);
  }

  /// Marks one proof-engine use of this session as complete.
  void endExecution() {
    final remaining = (_activeExecutionCounts[sessionId] ?? 1) - 1;
    if (remaining > 0) {
      _activeExecutionCounts[sessionId] = remaining;
    } else {
      _activeExecutionCounts.remove(sessionId);
    }
  }

  static void _complete(String sessionId) {
    _expiryTimers.remove(sessionId)?.cancel();
    _activeExecutionCounts.remove(sessionId);
    FeatureFlagRepository().clearBuilderRuntimeConfig(sessionId);
    unregisterBuilderSession(sessionId);
  }

  static void _scheduleExpiry(String sessionId, Object? value) {
    final expiresAt = value is String ? DateTime.tryParse(value) : null;
    if (expiresAt == null) return;
    _expiryTimers.remove(sessionId)?.cancel();
    final delay = expiresAt.difference(DateTime.now());
    _expiryTimers[sessionId] = Timer(delay.isNegative ? Duration.zero : delay, () => _expireWhenInactive(sessionId));
  }

  static void _expireWhenInactive(String sessionId) {
    if ((_activeExecutionCounts[sessionId] ?? 0) > 0) {
      _expiryTimers[sessionId] = Timer(_activeExpiryRetryDelay, () => _expireWhenInactive(sessionId));
      return;
    }
    _complete(sessionId);
  }

  /// Builder validates `clientVersion` as 1 to 64 characters; an invalid value
  /// would 400 and lose the refresh.
  static String? _boundedClientVersion(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty || trimmed.length > 64) return null;
    return trimmed;
  }

  static bool _isTransientSubmissionFailure(Object error) {
    if (error is BuilderVerificationException) return error.isTransient;
    return error is! ArgumentError && error is! FormatException;
  }

  static Map<String, dynamic> _asMap(Object? value, String name) {
    if (value is! Map) {
      throw FormatException('$name must be an object');
    }
    return <String, dynamic>{for (final entry in value.entries) entry.key.toString(): entry.value};
  }

  static Map<String, dynamic> _asMapOrEmpty(Object? value, String name) {
    if (value == null) return <String, dynamic>{};
    return _asMap(value, name);
  }

  /// Builder serves its own hosted images (scraped provider icons) as
  /// origin-relative paths such as `/images/<id>`; resolve them against the
  /// Builder origin so the image loader gets a fetchable URL.
  static Map<String, dynamic> _withAbsoluteProviderLogo(Map<String, dynamic> recipe, Uri baseUrl) {
    final provider = recipe['provider'];
    if (provider is! Map) return recipe;
    final logoUrl = provider['logoUrl'];
    if (logoUrl is! String || logoUrl.isEmpty) return recipe;
    return {
      ...recipe,
      'provider': {
        for (final entry in provider.entries) entry.key.toString(): entry.value,
        'logoUrl': resolveBuilderAssetUrl(logoUrl, baseUrl),
      },
    };
  }

  static AppInfo? _applicationInfo(Map<String, dynamic> bootstrap, Map<String, dynamic> session, Uri baseUrl) {
    final value = session['application'] ?? bootstrap['application'];
    if (value is! Map) return null;
    final application = <String, dynamic>{for (final entry in value.entries) entry.key.toString(): entry.value};
    final name = application['name']?.toString() ?? '';
    final rawLogoUrl = application['logoUrl']?.toString() ?? application['appImageUrl']?.toString() ?? '';
    final logoUrl = rawLogoUrl.isEmpty ? '' : resolveBuilderAssetUrl(rawLogoUrl, baseUrl);
    final id = application['id']?.toString() ?? application['applicationId']?.toString() ?? '';
    if (name.isEmpty && logoUrl.isEmpty && id.isEmpty) return null;
    final theme = session['theme'];
    final themeMap = theme is Map ? _asMap(theme, 'Builder session theme') : const <String, dynamic>{};
    final clientTheme = _asMapOrEmpty(themeMap['clientTheme'], 'Builder client theme');
    return AppInfo.fromJson(<String, dynamic>{
      'name': name,
      'appImageUrl': logoUrl,
      'isRecurring': application['isRecurring'],
      if (themeMap.isNotEmpty)
        'themeInfo': <String, dynamic>{
          ...clientTheme,
          'themeMode': clientTheme['themeMode'] ?? 'light',
          'appName': name,
          'preferredLocale': session['preferredLocale'] ?? themeMap['preferredLocale'],
          'termsAndConditionLink': themeMap['termsAndConditionLink'],
          'privacyPolicyLink': themeMap['privacyPolicyLink'],
        },
    });
  }

  static Map<String, String> _scriptParameters(Map<String, dynamic> recipe) {
    final values = recipe['scriptParamValues'];
    if (values is! Map) return const <String, String>{};
    return <String, String>{
      for (final entry in values.entries)
        if (entry.key is String && entry.value is String) entry.key as String: entry.value as String,
    };
  }

  static Set<String> _recipeTemplateVariables(Map<String, dynamic> recipe) {
    return _recipeTemplateStrings(recipe)
        .expand((template) => templateParamRegex.allMatches(template).map((match) => match.group(1)))
        .whereType<String>()
        .toSet();
  }

  static Iterable<String> _recipeTemplateStrings(Map<String, dynamic> recipe) sync* {
    yield* _strings(recipe['initialUrl'], recipe['geoLocation']);
    final requests = recipe['requests'];
    if (requests is! Iterable) return;
    for (final request in requests) {
      if (request is! Map) continue;
      yield* _strings(request['url'], request['requestBodyTemplate']);
      final headers = request['headers'];
      if (headers is Map) {
        yield* headers.values.whereType<String>();
      }
      final responseMatches = request['responseMatches'];
      if (responseMatches is Iterable) {
        for (final match in responseMatches) {
          if (match is Map && match['value'] is String) {
            yield match['value'] as String;
          }
        }
      }
      final responseRedactions = request['responseRedactions'];
      if (responseRedactions is Iterable) {
        for (final redaction in responseRedactions) {
          if (redaction is! Map) continue;
          yield* redaction.values.whereType<String>();
        }
      }
    }
  }

  static Iterable<String> _strings(Object? first, Object? second) sync* {
    if (first is String) yield first;
    if (second is String) yield second;
  }
}

/// Shapes proofs from the existing legacy engine for a direct Builder result.
class BuilderProofResultAdapter {
  const BuilderProofResultAdapter._();

  /// Creates one Builder provider result without mutating or re-verifying [proofs].
  static Map<String, dynamic> providerResult({
    required String providerId,
    required String resolvedVersion,
    required Iterable<CreateClaimOutput> proofs,
  }) {
    return <String, dynamic>{
      'providerId': providerId,
      'resolvedVersion': resolvedVersion,
      'requests': [for (final proof in proofs) _request(proof)],
    };
  }

  static Map<String, dynamic> _request(CreateClaimOutput proof) {
    final providerRequest = proof.providerRequest;
    return <String, dynamic>{
      if (providerRequest?.requestHash != null) 'requestId': providerRequest!.requestHash,
      if (providerRequest?.url != null) 'url': providerRequest!.url,
      if (providerRequest != null) 'method': providerRequest.method.name,
      // `toJson` preserves `witnesses[].claimAttestation` exactly as returned
      // by the legacy attestor. Do not deserialize/reconstruct this map.
      'proof': _normaliseRequestProof(proof),
      if (proof.publicData is Map) 'extractedParameters': proof.publicData,
    };
  }

  /// Adds the cross-SDK field omitted by this mobile model without changing
  /// any proof keys or values.
  ///
  /// The encode/decode round-trip is load-bearing. `CreateClaimOutput.toJson()`
  /// leaves nested members as Dart objects — `create_claim.g.dart` assigns
  /// `instance.claimData`, not `instance.claimData.toJson()` — which `jsonEncode`
  /// handles but a direct reader does not. The Builder request models read the
  /// map directly: `ReclaimRequestProof.fromJson` does
  /// `ReclaimRequestProofClaimData.fromJson(json['claimData'])!`, and that returns null
  /// for anything that is not a Map, so submission died on a null-check with the
  /// proof already generated. `witnesses` failed the same way, silently — its
  /// `listFromJson` drops entries it cannot parse, so the proof would have been
  /// submitted with no witnesses at all.
  static Map<String, dynamic> _normaliseRequestProof(CreateClaimOutput proof) {
    final rawProof = json.decode(json.encode(proof)) as Map<String, dynamic>;
    return <String, dynamic>{
      'identifier': rawProof['identifier'],
      'claimData': rawProof['claimData'],
      'signatures': rawProof['signatures'],
      'witnesses': rawProof['witnesses'],
      'extractedParameterValues':
          rawProof['extractedParameterValues'] ?? _extractedParameterValues(proof.claimData.context),
      if (rawProof.containsKey('publicData')) 'publicData': rawProof['publicData'],
      if (rawProof.containsKey('taskId')) 'taskId': rawProof['taskId'],
      if (rawProof.containsKey('teeAttestation')) 'teeAttestation': rawProof['teeAttestation'],
    };
  }

  static Map<String, dynamic> _extractedParameterValues(String context) {
    try {
      final decoded = json.decode(context);
      if (decoded is! Map || decoded['extractedParameters'] is! Map) {
        return const <String, dynamic>{};
      }
      final values = decoded['extractedParameters'] as Map;
      return <String, dynamic>{for (final entry in values.entries) entry.key.toString(): entry.value};
    } on FormatException {
      return const <String, dynamic>{};
    }
  }
}

/// Error returned by Builder.
class BuilderVerificationException implements Exception {
  /// Creates an API error with its HTTP [statusCode] and response [body].
  const BuilderVerificationException(this.statusCode, this.body);

  /// HTTP status returned by Builder.
  final int statusCode;

  /// Response body, useful for diagnostics but potentially sensitive.
  final String body;

  /// Builder's machine-readable reason from a problem body (`reasonCode`, else
  /// `reason`), when present.
  String? get reasonCode {
    try {
      final decoded = json.decode(body);
      if (decoded is Map) {
        final value = decoded['reasonCode'] ?? decoded['reason'];
        if (value is String && value.isNotEmpty) return value;
      }
    } on FormatException {
      // Plain-text body.
    }
    return null;
  }

  /// Whether repeating the same request may succeed.
  bool get isTransient => statusCode == 408 || statusCode == 429 || statusCode >= 500;

  @override
  String toString() => 'BuilderVerificationException($statusCode)';
}

/// Builder could not be reached (socket, TLS, I/O, or HTTP client failure), so
/// there is no HTTP status. Always retryable, unlike a Builder 4xx response.
class BuilderTransportException extends BuilderVerificationException {
  /// Creates a transport failure with a diagnostic [message].
  const BuilderTransportException(String message) : super(0, message);

  @override
  bool get isTransient => true;

  @override
  String? get reasonCode => null;

  @override
  String toString() => 'BuilderTransportException($body)';
}

/// Returns the link mode without parsing a legacy template.
ReclaimVerificationMode verificationModeForUri(Uri uri) => ReclaimVerificationLink.fromUri(uri).mode;
