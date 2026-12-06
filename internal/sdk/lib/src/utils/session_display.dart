/// Helpers for what a claimant-facing Verification Client shows on screen.
///
/// These trim what the *claimant* sees. They never touch what is proved, sent
/// to the Builder, or copied to the clipboard — a session id is still copied
/// in full, and every parameter still reaches the attestor.
library;

/// How many leading characters of a session id a claimant sees.
const int kShortSessionIdLength = 10;

/// A session id shortened for display.
///
/// A full id is a 36-character UUID that means nothing to a claimant and
/// crowds out the rest of the row. Stripping the hyphens first packs more of
/// the id into the same character budget. The leading characters are enough
/// to read one back to support, and the widgets that show this still copy
/// the full id on tap.
String shortSessionId(String sessionId) {
  final strippedSessionId = sessionId.replaceAll('-', '');
  if (strippedSessionId.length <= kShortSessionIdLength) return strippedSessionId;
  return strippedSessionId.substring(0, kShortSessionIdLength);
}

/// Whether a proving parameter is plumbing rather than something the claimant
/// is proving.
///
/// Session context reaches the attestor as template parameters named
/// `context.<key>` and `context_<key>` (see
/// `BuilderVerificationSession.templateParameters`). They belong in the proof,
/// but a claimant reading "context.reclaimSessionId" learns nothing — and the
/// context is consumer-owned, so its values can be personal data. Callers keep
/// them in the proof and hide them from the UI.
bool isInternalParamKey(String key) {
  return key.startsWith('context.') || key.startsWith('context_');
}
