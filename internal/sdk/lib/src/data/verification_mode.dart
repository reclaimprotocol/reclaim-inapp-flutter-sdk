import 'package:meta/meta.dart';

/// The protocol selected by an incoming verification link.
///
/// Links without `api=2` (including links with another value) remain legacy
/// links. This default is intentional so existing integrations keep their
/// behaviour when Builder support is added.
enum ReclaimVerificationMode {
  /// The existing signed `template` request format.
  legacy,

  /// A Builder session link identified by `api=2`.
  builder,
}

/// Parsed routing information for a verification deep link.
@immutable
class ReclaimVerificationLink {
  /// Creates routing information for [uri].
  const ReclaimVerificationLink({required this.uri, required this.mode, this.sessionId, this.diagnosticMode = false});

  /// The original deep link.
  final Uri uri;

  /// The selected verification protocol.
  final ReclaimVerificationMode mode;

  /// The Builder session identifier, when the link is a Builder link.
  final String? sessionId;

  /// Whether this Builder link explicitly enables diagnostic logging.
  ///
  /// This is true only for an exact `diag=1`; legacy links ignore the field.
  final bool diagnosticMode;

  /// Returns `true` only when the query contains exactly `api=2`.
  bool get isBuilder => mode == ReclaimVerificationMode.builder;

  /// Parses [uri] without interpreting legacy template data.
  ///
  /// A missing or unknown `api` value is legacy by design. Builder links must
  /// include a non-empty `sessionId`; this prevents accidentally treating an
  /// incomplete Builder link as a legacy request.
  factory ReclaimVerificationLink.fromUri(Uri uri) {
    final isBuilder = uri.queryParameters['api'] == '2';
    if (!isBuilder) {
      return ReclaimVerificationLink(uri: uri, mode: ReclaimVerificationMode.legacy);
    }

    final sessionId = uri.queryParameters['sessionId'];
    if (sessionId == null || sessionId.trim().isEmpty) {
      throw const FormatException('Builder verification links require a sessionId query parameter');
    }

    return ReclaimVerificationLink(
      uri: uri,
      mode: ReclaimVerificationMode.builder,
      sessionId: sessionId,
      diagnosticMode: uri.queryParameters['diag'] == '1',
    );
  }
}
