import 'package:http/http.dart' as http;

import 'override.dart';

/// Configures the transport used for Builder verification sessions.
///
/// This override selects the direct Builder API and registered Verification
/// Client. It does not override session bootstrap data, provider recipes,
/// attestor authorization, lifecycle events, or result destinations.
class ReclaimBuilderVerificationOverride extends ReclaimOverride<ReclaimBuilderVerificationOverride> {
  /// Creates a Builder transport override.
  ///
  /// [baseUrl] defaults to [defaultBaseUrl] and [verificationClientId] to
  /// [inAppSdkVerificationClientId], so a host that embeds the in-app SDK
  /// directly against production Builder needs no arguments.
  const ReclaimBuilderVerificationOverride({
    this.baseUrl = defaultBaseUrl,
    this.verificationClientId = inAppSdkVerificationClientId,
    this.httpClient,
  });

  /// Fixed, deployment-independent id for the in-app SDK verification client.
  ///
  /// This value mirrors the `inapp-sdk` entry in Builder's
  /// `BUILTIN_CLIENT_IDS` registry (`builder` repo,
  /// `packages/app/src/verification/builtin-clients.ts`). The two copies are
  /// necessarily duplicated across repos; changing one without the other
  /// breaks every host that relies on the default.
  static const String inAppSdkVerificationClientId = '00000000-0000-4000-8000-000000000003';

  /// Production Builder origin, shared with the portal and the verifier app.
  static const String defaultBaseUrl = 'https://build.reclaimprotocol.org';

  /// HTTPS origin of the Builder API.
  ///
  /// Defaults to [defaultBaseUrl]. Set it only for another Builder deployment.
  final String baseUrl;

  /// UUID of the registered Verification Client.
  ///
  /// Defaults to [inAppSdkVerificationClientId]. A host that acts as a
  /// different Verification Client, such as the verifier app, must pass its
  /// own id explicitly.
  final String verificationClientId;

  /// Optional HTTP client used for Builder API requests.
  ///
  /// Native add-to-app hosts cannot provide this value through Pigeon. Use it
  /// only when integrating the Dart SDK directly.
  final http.Client? httpClient;

  /// Returns a copy with the provided transport values replaced.
  @override
  ReclaimBuilderVerificationOverride copyWith({
    String? baseUrl,
    String? verificationClientId,
    http.Client? httpClient,
  }) {
    return ReclaimBuilderVerificationOverride(
      baseUrl: baseUrl ?? this.baseUrl,
      verificationClientId: verificationClientId ?? this.verificationClientId,
      httpClient: httpClient ?? this.httpClient,
    );
  }
}
