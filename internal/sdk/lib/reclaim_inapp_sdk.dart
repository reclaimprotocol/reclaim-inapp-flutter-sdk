import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:synchronized/synchronized.dart';

import 'src/controller.dart';
import 'src/data/create_claim.dart';
import 'src/data/identity.dart';
import 'src/data/verification/verification.dart';
import 'src/exception/exception.dart';
import 'src/logging/logging.dart';
import 'src/services/builder_recipe_adapter.dart';
import 'src/services/builder_verification.dart';
import 'src/ui/verification/route.dart';
import 'src/widgets/claim_creation/claim_creation.dart' show ClaimCreationController;

export 'src/data/data.dart';
export 'src/exception/exception.dart';
export 'src/services/services.dart';
export 'src/theme/theme.dart';
export 'src/usecase/usecase.dart';
export 'src/utils/dio.dart';
export 'src/utils/http/http.dart';
export 'src/utils/provider_performance_report.dart';

final _verificationStartLock = Lock(reentrant: true);

class _PendingVerifications {
  _PendingVerifications() {
    final log = logging.child('_PendingVerifications');
    log.fine('adding pending verifications. hashCode: $hashCode');
    pending.add(this);
  }

  VerificationController? controller;
  Future<dynamic>? navigationResult;

  static final List<_PendingVerifications> pending = [];

  Future<bool> cancel() async {
    final log = logging.child('_PendingVerifications');

    pending.remove(this);

    log.fine('cancelling pending verifications');

    final ctrl = controller;
    if (ctrl == null) {
      log.config('no previous verification controller found');
      return false;
    }

    ctrl.cancelVerification('Verification cancelled because another verification was started');

    final result = navigationResult;
    if (result != null) {
      // wait for verification view to close
      await result;
    } else {
      log.config('no previous verification navigation found');
    }

    return true;
  }

  void remove() {
    controller = null;
    navigationResult = null;
    pending.remove(this);
  }
}

class ReclaimVerification {
  final BuildContext context;
  final NavigatorState _navigatorState;
  final ScaffoldMessengerState _scaffoldMessengerState;

  ReclaimVerification.of(this.context)
    : _navigatorState = Navigator.of(context),
      _scaffoldMessengerState = ScaffoldMessenger.of(context);

  static final _log = logging.child('ReclaimVerification');

  Future<bool> cancelPendingVerifications() async {
    final pending = [..._PendingVerifications.pending];

    _log.fine('cancelling pending verifications. count: ${pending.map((v) => v.hashCode).join(', ')}');

    if (pending.isEmpty) return false;

    await Future.wait(pending.map((v) => v.cancel()));

    return true;
  }

  Future<ReclaimVerificationResult> startVerification({
    required ReclaimVerificationRequest request,
    ReclaimVerificationOptions options = const ReclaimVerificationOptions(),
  }) async {
    // A reference to the same controller instance used within the try block.
    // Only used to get access to the controller in finally block.
    VerificationController? controllerRef;
    try {
      _log.event(Level.INFO.withEvent(LogEventType.VERIFICATION_FLOW_STARTED), 'starting verification');

      late final _PendingVerifications attempt;
      late final VerificationController controller;
      late final Future<dynamic> navigationResultFuture;

      await _verificationStartLock.synchronized(() async {
        await cancelPendingVerifications();

        attempt = _PendingVerifications();

        if (request.providerId.trim().isEmpty) {
          _log.event(Level.SEVERE.withEvent(LogEventType.INVALID_REQUEST_RECLAIM_EXCEPTION), 'Provider ID is required');
          throw const InvalidRequestReclaimException('Provider ID is required');
        }

        controller = VerificationController(request: request, options: options);

        attempt.controller = controller;
        controllerRef = controller;

        navigationResultFuture = _navigatorState.push(VerificationViewPageRoute(verificationController: controller));

        attempt.navigationResult = navigationResultFuture;

        // request to dismiss when verification view is closed but there is no result. dismiss request will be ignored if verification is already completed.
        unawaited(navigationResultFuture.then((_) => controller.dismissVerification()));

        try {
          await controller.initialize();
        } catch (e, s) {
          _log.severe('Error initializing verification', e, s);
          controller.updateException(
            ReclaimVerificationProviderLoadException('Error initializing verification. Cause: $e\nStack: $s'),
          );
        }
      });

      return await controller.response.whenComplete(() async {
        // wait for verification view to close before disposing the controller because the controller may still be in use.
        await navigationResultFuture;
        try {
          _scaffoldMessengerState.clearSnackBars();
        } catch (e, s) {
          _log.severe('Error clearing snack bars', e, s);
        }
        attempt.remove();
        // The owner should dispose controller after consumer child is disposed.
        controller.dispose();
      });
    } finally {
      final SessionIdentity identity = SessionIdentity.mergeWithLatest(
        appId: request.applicationId,
        providerId: request.providerId,
        sessionId: () {
          final id = controllerRef?.maybeIdentity?.sessionId;
          if (id != null && id.isNotEmpty) {
            return id;
          }
          return 'unknown';
        }(),
      );
      uploadDiagnosticLogs(sessionIdentityFallack: identity);
    }
  }

  /// Runs the [session] recipes in server-provided order with the existing proof
  /// engine.
  ///
  /// This method does not call legacy session or provider endpoints, and it
  /// does not submit the result. After a successful call, report the terminal
  /// lifecycle event and submit [BuilderVerificationResult.results] through
  /// [BuilderVerificationSession.submitResult].
  Future<BuilderVerificationResult> startBuilderVerification({
    required BuilderVerificationSession session,
    ReclaimVerificationOptions options = const ReclaimVerificationOptions(),
  }) async {
    session.beginExecution();
    return Future.sync(() async {
      await requestBuilderConsent(session);
      final recipes = [
        for (var index = 0; index < session.recipes.length; index++)
          BuilderRecipeAdapter.toHttpProvider(
            session.recipes[index],
            index: index,
            templateParameters: session.templateParameters(recipe: session.recipes[index]),
          ),
      ];
      final results = <Map<String, dynamic>>[];
      final proofs = <CreateClaimOutput>[];
      final applicationId = session.applicationId;

      for (var index = 0; index < recipes.length; index++) {
        final provider = recipes[index];
        final recipe = session.recipes[index];
        final parameters = session.templateParameters(recipe: recipe);
        final providerId = provider.name;
        if (providerId == null || providerId.isEmpty) {
          throw const FormatException('Builder recipe providerId is missing');
        }
        final resolvedVersion = recipe['resolvedVersion']?.toString() ?? '';
        final eventData = <String, dynamic>{
          'providerId': providerId,
          'resolvedVersion': resolvedVersion,
          'ordinal': index,
        };
        await session.reportCanonicalEventBestEffort(
          BuilderVerificationEvent.verificationProviderStarted,
          eventData: eventData,
        );
        // `request_matched` and `request_claim_created` are reported per
        // request from the claim-creation webview (`view.dart`), at the
        // point a matched request or a provider script actually starts a
        // claim. Reporting them here, before `startVerification` runs, would
        // describe the recipe's declared request count rather than an
        // observed claim start.

        late final ReclaimVerificationResult response;
        try {
          response = await startVerification(
            request: ReclaimVerificationRequest(
              applicationId: applicationId,
              // The legacy proof engine writes this object into claimData.context.
              // Preserve nested TEE binding data; flattening it into template
              // parameters would drop attestationNonceData.
              contextString: session.contextString,
              providerId: providerId,
              parameters: parameters,
              sessionProvider: () => ReclaimSessionInformation(
                sessionId: session.sessionId,
                // Sentinels only satisfy existing engine invariants. Builder mode
                // skips every legacy session endpoint and gets authorization from
                // the bridge's session-scoped attestor endpoint.
                signature: 'builder',
                timestamp: 'builder',
                version: ProviderVersionExact(resolvedVersion),
              ),
              builderExecution: BuilderVerificationExecution(
                provider: provider,
                appInfo: session.appInfo,
                diagnosticMode: session.diagnosticMode,
                reportEvent: (event, eventData) async {
                  final parsed = BuilderVerificationEvent.fromJson(event);
                  if (parsed == null || parsed == BuilderVerificationEvent.unknownDefaultOpenApi) return;
                  await session.reportCanonicalEventBestEffort(
                    parsed,
                    eventData: <String, dynamic>{
                      ...eventData ?? const <String, dynamic>{},
                      'providerId': providerId,
                      'resolvedVersion': resolvedVersion,
                      'ordinal': index,
                    },
                  );
                },
                attestorAuthenticationRequest: () async {
                  return session.client.getAttestorAuthentication(session.sessionId);
                },
              ),
            ),
            options: options.copyWith(canAutoSubmit: true),
          );
        } catch (error) {
          // `startVerification` failed for the whole provider, before any
          // one request's claim attempt is identifiable, so there is no
          // `requestHash` here to look an attempt count up by. `attempt: 1`
          // is the honest value at this scope, not a placeholder.
          await session.reportCanonicalEventBestEffort(
            BuilderVerificationEvent.requestClaimFailed,
            eventData: <String, dynamic>{...eventData, 'attempt': 1, ...builderFailureEventData(error)},
          );
          rethrow;
        }
        proofs.addAll(response.proofs);
        for (var claimIndex = 0; claimIndex < response.proofs.length; claimIndex++) {
          final providerRequest = response.proofs[claimIndex].providerRequest;
          // The webview that ran this provider recorded the attempt count as
          // it emitted `request_claim_created` for each requestHash, on the
          // `ClaimCreationController` instance for this provider's route
          // (`ClaimCreationController.lastInstance`, the same bridge
          // `client_operator.dart` already uses to reach claim-creation state
          // from outside the widget tree). That route has already closed by
          // the time `startVerification` returns above, but the controller's
          // last value survives disposal, so the count for whichever attempt
          // finally produced this proof is still readable here — reporting
          // the same number `request_claim_created` reported lets an analyst
          // pair the two events.
          final attempt =
              ClaimCreationController.lastInstance?.value.attemptCountByRequestId[providerRequest?.requestHash] ?? 1;
          final claimEventData = <String, dynamic>{
            ...eventData,
            'requestOrdinal': claimIndex,
            'attempt': attempt,
            if (providerRequest?.requestHash != null) 'requestId': providerRequest!.requestHash,
          };
          await session.reportCanonicalEventBestEffort(
            BuilderVerificationEvent.requestClaimCompleted,
            eventData: claimEventData,
          );
        }
        await session.reportCanonicalEventBestEffort(
          BuilderVerificationEvent.verificationProviderCompleted,
          eventData: <String, dynamic>{
            ...eventData,
            'requestCount': provider.requestData.length,
            'proofCount': response.proofs.length,
          },
        );
        results.add(
          BuilderProofResultAdapter.providerResult(
            providerId: providerId,
            resolvedVersion: resolvedVersion,
            proofs: response.proofs,
          ),
        );
      }
      await session.reportCanonicalEventBestEffort(
        BuilderVerificationEvent.verificationProofsCompleted,
        eventData: <String, dynamic>{
          'expectedProviderCount': recipes.length,
          'completedProviderCount': results.length,
          'expectedRequestCount': recipes.fold<int>(0, (count, provider) => count + provider.requestData.length),
          'completedRequestCount': proofs.length,
          'completedProofCount': proofs.length,
        },
      );
      return BuilderVerificationResult(proofs: proofs, results: results);
    }).whenComplete(session.endExecution);
  }

  /// Shows the session's localized organization consent before any provider
  /// page is opened. Sessions without a consent block continue immediately.
  Future<void> requestBuilderConsent(BuilderVerificationSession session) async {
    final consentValue = session.theme?['consent'];
    if (consentValue is! Map || consentValue.isEmpty) return;
    final consent = <String, dynamic>{for (final entry in consentValue.entries) entry.key.toString(): entry.value};
    final locale = Localizations.localeOf(context).toLanguageTag();
    final preferredLocale = (session.session['preferredLocale'] ?? session.theme?['preferredLocale'])?.toString();
    final locales = [if (preferredLocale != null && preferredLocale.isNotEmpty) preferredLocale, locale];
    final title = _localizedConsentText(consent['title'], locales) ?? 'Before you continue';
    final disclaimer = _localizedConsentText(consent['disclaimer'], locales);
    final button = _localizedConsentText(consent['continueButtonLabel'], locales) ?? 'Continue';
    final bodyValue = consent['body'];
    final singleBody = _localizedConsentText(bodyValue, locales);
    final body = bodyValue is List
        ? bodyValue.map((item) => _localizedConsentText(item, locales)).whereType<String>().toList()
        : singleBody == null
        ? <String>[]
        : <String>[singleBody];

    await session.reportCanonicalEventBestEffort(BuilderVerificationEvent.consentViewed);
    if (!context.mounted) {
      throw const ReclaimVerificationCancelledException('Consent screen is no longer available');
    }
    final accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final paragraph in body)
                  Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(paragraph)),
                if (disclaimer != null) Text(disclaimer, style: Theme.of(dialogContext).textTheme.bodySmall),
              ],
            ),
          ),
          actions: [TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(button))],
        ),
      ),
    );
    if (accepted != true) {
      throw const ReclaimVerificationCancelledException('Consent was not accepted');
    }
    await session.reportCanonicalEventBestEffort(BuilderVerificationEvent.consentAgreed);
  }
}

String? _localizedConsentText(Object? value, List<String> locales) {
  if (value is String && value.isNotEmpty) return value;
  if (value is! Map || value.isEmpty) return null;
  if (value['values'] case final Map localizedValues) value = localizedValues;
  final entries = value.entries.where((entry) => entry.value is String && (entry.value as String).isNotEmpty).toList();
  if (entries.isEmpty) return null;
  for (final locale in locales) {
    final normalized = locale.replaceAll('_', '-').toLowerCase();
    for (final entry in entries) {
      if (entry.key.toString().replaceAll('_', '-').toLowerCase() == normalized) {
        return entry.value as String;
      }
    }
    final language = normalized.split('-').first;
    for (final entry in entries) {
      if (entry.key.toString().replaceAll('_', '-').toLowerCase().split('-').first == language) {
        return entry.value as String;
      }
    }
  }
  for (final entry in entries) {
    if (entry.key.toString().toLowerCase() == 'en') {
      return entry.value as String;
    }
  }
  return entries.first.value as String;
}

/// The unsubmitted outcome of
/// [ReclaimVerification.startBuilderVerification].
class BuilderVerificationResult {
  /// Creates a Builder execution result.
  const BuilderVerificationResult({required this.proofs, required this.results});

  /// Legacy proof objects for consumers that display or inspect proofs.
  final List<CreateClaimOutput> proofs;

  /// Bridge-ready provider results containing unmodified legacy proofs.
  final List<Map<String, dynamic>> results;
}
