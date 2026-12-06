import '../../attestor/data/attestor/auth.dart' show AttestorAuthenticationRequest;
import '../../exception/exception.dart';
import '../../logging/logging.dart';
import '../app_info.dart';
import '../providers.dart';
import '../session.dart';
import '../verification_request/verification_request.dart';

export 'package:reclaim_inapp_sdk/src/data/session.dart';

export '../verification_request/verification_request.dart';
export 'version.dart';

/// Supplies bridge-authorized inputs for one Builder recipe.
///
/// Use this only for an authenticated `api=2` session. It lets the existing
/// claim-creation UI run the converted recipe without legacy provider or
/// session endpoints.
class BuilderVerificationExecution {
  /// Creates Builder execution inputs for one resolved provider recipe.
  const BuilderVerificationExecution({
    required this.provider,
    required this.attestorAuthenticationRequest,
    required this.reportEvent,
    required this.diagnosticMode,
    this.appInfo,
  });

  /// Builder recipe converted to the legacy provider model.
  final HttpProvider provider;

  /// Fetches attestor authorization scoped to this Builder session and
  /// [provider].
  final Future<AttestorAuthenticationRequest?> Function() attestorAuthenticationRequest;

  /// Reports an observed Builder lifecycle event without failing verification.
  final Future<void> Function(String event, Map<String, dynamic>? eventData) reportEvent;

  /// Whether sensitive, bounded diagnostic events are enabled for this run.
  final bool diagnosticMode;

  /// Organization branding supplied by the Builder bootstrap response.
  final AppInfo? appInfo;
}

class ReclaimVerificationRequest {
  final SessionProvider sessionProvider;
  final String providerId;
  final String applicationId;
  final String? contextString;
  final Map<String, String> parameters;
  final BuilderVerificationExecution? builderExecution;

  /// Branding supplied by Builder, when this is a Builder request.
  AppInfo? get appInfo => builderExecution?.appInfo;

  const ReclaimVerificationRequest({
    required this.applicationId,
    this.contextString,
    required this.providerId,
    required this.sessionProvider,
    this.parameters = const {},
    this.builderExecution,
  });

  factory ReclaimVerificationRequest.fromSdkRequest(ClientSdkVerificationRequest template) {
    final log = logging.child('request');
    try {
      final versionConstraintExpression = template.providerVersion ?? '';
      final resolvedVersion = template.resolvedProviderVersion;

      return ReclaimVerificationRequest(
        // allow template, and applicationId to be null.
        applicationId: template.applicationId ?? '',
        providerId: template.providerId ?? '',
        sessionProvider: () {
          return ReclaimSessionInformation(
            sessionId: template.sessionId ?? '',
            signature: template.signature ?? '',
            timestamp: template.timestamp ?? '',
            // SDK (external js sdk) initiated sessions provides resolved version for a verification session.
            version: ProviderVersionExact(
              resolvedVersion != null && resolvedVersion.isNotEmpty ? resolvedVersion : '',
              versionExpression: versionConstraintExpression,
            ),
            sessionToken: template.sessionToken,
          );
        },
        parameters: template.parameters ?? const {},
        contextString: template.contextString,
      );
    } catch (e, s) {
      log.severe('Request creation failed from sdk url', e, s);
      throw const InvalidRequestReclaimException('Request creation failed from sdk url');
    }
  }
}
