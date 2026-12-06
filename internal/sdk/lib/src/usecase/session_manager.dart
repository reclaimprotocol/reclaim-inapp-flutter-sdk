import 'dart:async';

import '../../reclaim_inapp_sdk.dart';
import '../constants.dart';
import '../logging/logging.dart';
import '../utils/future.dart';

export 'package:reclaim_inapp_sdk/src/services/session.dart';

class SessionStartResponse {
  final SessionIdentity identity;
  final ReclaimSessionInformation sessionInformation;

  const SessionStartResponse({required this.identity, required this.sessionInformation});
}

class SessionManager {
  const SessionManager();

  Future<SessionStartResponse> startSession(
    String applicationId,
    String providerId,
    SessionProvider sessionProvider, {
    bool reportLegacyLifecycle = true,
  }) async {
    try {
      final session = await sessionProvider();

      final identity = SessionIdentity.updateLatest(
        SessionIdentity(appId: applicationId, providerId: providerId, sessionId: session.sessionId),
      );

      if (reportLegacyLifecycle) {
        await onSessionStarted(session.sessionId);
      }

      return SessionStartResponse(identity: identity, sessionInformation: session);
    } on ReclaimSessionException {
      rethrow;
    } catch (e, s) {
      logging.event(Level.SEVERE.withEvent(LogEventType.RECLAIM_INIT_SESSION_EXCEPTION), 'Error session start', e, s);
      throw const ReclaimInitSessionException('Could not start session');
    }
  }

  Future<void> onSessionStarted(String sessionId) async {
    try {
      // Calling this which may throw [ReclaimSessionException].
      // If this is done in the UI, the experience on error may cause the UI abruptly closing which is not a good ux.
      await ReclaimSession.updateSession(sessionId, SessionStatus.USER_STARTED_VERIFICATION);
    } on ReclaimSessionException {
      rethrow;
    } catch (e, s) {
      logging.severe('Error updating session', e, s);
      // ignoring other exceptions to silently continue verification
    }
  }

  Future<void> onRequestedProvidersFetched({
    required String applicationId,
    required String providerId,
    required String sessionId,
    required bool useTEE,
  }) async {
    unawaited(
      ReclaimSession.sendLogs(
        appId: applicationId,
        providerId: providerId,
        sessionId: sessionId,
        logType: LogEventType.FETCHED_PROVIDERS,
        metadata: {'useTEE': useTEE},
      ),
    );
  }

  Future<void> onReclaimException({
    required String applicationId,
    required String providerId,
    required String sessionId,
    required ReclaimException exception,
    String? errorCallbackUrl,
  }) async {
    unawaitedSequence([
      ReclaimSession.sendLogs(
        appId: applicationId,
        sessionId: sessionId,
        providerId: providerId,
        logType: LogEventType.RECLAIM_EXCEPTION,
        metadata: {'exception': exception},
      ),
      if (exception is ReclaimVerificationProviderScriptException)
        ReclaimSession.sendErrorCallback(
          sessionId: sessionId,
          error: {'type': 'ProviderError', 'message': exception.message, ...?exception.providerError},
          callbackUrl: errorCallbackUrl,
        ),
    ]);
  }

  Future<void> onProofSubmitted({
    required String applicationId,
    required String providerId,
    required String sessionId,
    bool isAIProofs = false,
    bool isInAppSdk = false,
  }) async {
    final status = isAIProofs ? SessionStatus.AI_PROOF_SUBMITTED : SessionStatus.PROOF_SUBMITTED;
    await ReclaimSession.updateSession(sessionId, status, metadata: isInAppSdk ? {'isInAppSdk': isInAppSdk} : null);
  }

  Future<void> onProofSubmissionFailed({
    required String applicationId,
    required String providerId,
    required String sessionId,
    bool isInAppSdk = false,
  }) async {
    await ReclaimSession.updateSession(
      sessionId,
      SessionStatus.PROOF_SUBMISSION_FAILED,
      metadata: isInAppSdk ? {'isInAppSdk': isInAppSdk} : null,
    );
  }

  Future<void> onManualVerificationRequestSubmitted({
    required String applicationId,
    required String sessionId,
    required String providerId,
  }) async {
    unawaitedSequence([
      ReclaimSession.sendLogs(
        appId: applicationId,
        sessionId: sessionId,
        providerId: providerId,
        logType: LogEventType.PROOF_MANUAL_VERIFICATION_SUBMITTED,
      ),
      ReclaimSession.updateSession(sessionId, SessionStatus.PROOF_MANUAL_VERIFICATION_SUBMITED),
    ]);
  }

  Future<void> onLoginDetected({
    required String applicationId,
    required String sessionId,
    required String providerId,
    required String url,
    required String indicator,
  }) async {
    await ReclaimSession.sendLogs(
      appId: applicationId,
      sessionId: sessionId,
      providerId: providerId,
      logType: LogEventType.AUTH_GATE_NOT_DETECTED,
      metadata: {'url': logging.wrapPII(url), 'indicator': indicator},
    );
  }

  Future<void> onLoginRequiredDetected({
    required String applicationId,
    required String sessionId,
    required String providerId,
    required String url,
    required String indicator,
  }) async {
    await ReclaimSession.sendLogs(
      appId: applicationId,
      sessionId: sessionId,
      providerId: providerId,
      logType: LogEventType.AUTH_REQUIRED,
      metadata: {'url': logging.wrapPII(url), 'indicator': indicator},
    );
  }

  Uri getDefaultCallbackUrl(String sessionId) {
    return Uri.parse(ReclaimUrls.DEFAULT_CALLBACK_URL_PATH).replace(queryParameters: {'callbackId': sessionId});
  }

  Future<AttestorAuthenticationRequest?> requestAttestorAuth(
    SessionAttestorAuthRequest sessionAttestorAuthRequest,
  ) async {
    return ReclaimSession.requestAttestorAuth(sessionAttestorAuthRequest);
  }
}
