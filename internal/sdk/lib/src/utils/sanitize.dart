Map<K, V>? ensureMap<K, V>(dynamic data) {
  if (data is Map) {
    if (data is Map<K, V>) {
      return data;
    }
    return <K, V>{
      for (final entry in data.entries.where((e) => e.key is K && e.value is V)) (entry.key as K): entry.value as V,
    };
  }
  return null;
}

const _redacted = '[REDACTED]';

// Key names are matched with a short leading `[\w-]` run so prefixed forms
// (`access_token`, `user_email`, `x-card-number`, `billingAccountNumber`) are
// still redacted. The run is bounded because its length is the dominant cost
// of the scan.
const _keyPrefix = r'[\w-]{0,16}';

const _secretKeys =
    r'(?:secret|password|passwd|pwd|token|api[_-]?key|private[_-]?key|access[_-]?key|client[_-]?secret)';

const _piiKeys =
    r'(?:email|mail|phone|phone[_-]?number|mobile(?:[_-]?number)?|msisdn|first[_-]?name|last[_-]?name|full[_-]?name'
    r'|dob|date[_-]?of[_-]?birth|birth[_-]?date|aadhaar|aadhar|aadhaar[_-]?number|pan|pan[_-]?number|ssn'
    r'|passport(?:[_-]?number)?|account(?:[_-]?number)?|bank[_-]?account|ifsc|iban|card[_-]?number|cvv)';

// Every branch below is anchored on a word boundary (`\b`) so the regex engine
// can skip non-boundary start positions instead of trying all ~13 alternatives
// at every character. Without it a 2KB message costs ~3ms and a 200KB provider
// payload ~360ms — on the UI isolate, per log record. Keep new branches inside
// the `\b(?:...)` group; a branch starting with a non-word character (like the
// PEM block) has no boundary before it and must stay outside.
//
// This pattern is the credential tier only (see [redactCredentials]). Personal
// data (email, phone, and the other [_piiKeys]) is matched separately by
// [_personalDataPattern] so a caller can drop one tier without the other.
final _credentialPattern = RegExp(
  r'-----BEGIN[^-]*PRIVATE[^-]*KEY-----[\s\S]*?-----END[^-]*PRIVATE[^-]*KEY-----'
  r'|\b(?:'
  r'set-cookie\s*[:=]\s*[^\n;,]+'
  r'|(?<!set-)cookie\s*[:=]\s*[^\n]+'
  r'|authorization\s*[:=]\s*[^\n\r,}]+'
  r'|bearer\s+\S+'
  r'|eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]+'
  '|$_keyPrefix$_secretKeys'
  r'\s*[:=]\s*\S+'
  '|${_keyPrefix}proof(?:String)?'
  r'\s*[:=]\s*\S+'
  '|$_keyPrefix'
  r'(?:(?:request|response)[Bb]ody|payload|body)\s*[:=]\s*\S+'
  r')',
  caseSensitive: false,
);

// URL query params carrying PII — value runs until next `&`, whitespace, or
// structural punctuation. Catches URL-encoded forms (for example,
// `email=foo%40bar.com`) that the plain-email pattern below would miss.
final _personalDataPattern = RegExp(
  r'\b(?:'
  '$_keyPrefix$_piiKeys'
  r'\s*=\s*[^&\s,;}"\x27]+'
  r'|[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}'
  r')',
  caseSensitive: false,
);

String _replaceSensitiveMatch(Match match) {
  final m = match[0]!;

  // Fast path for keys separated by colon or equals
  int colonIdx = m.indexOf(':');
  int eqIdx = m.indexOf('=');
  int sepIdx = -1;

  if (colonIdx != -1 && eqIdx != -1) {
    sepIdx = colonIdx < eqIdx ? colonIdx : eqIdx;
  } else if (colonIdx != -1) {
    sepIdx = colonIdx;
  } else {
    sepIdx = eqIdx;
  }

  if (sepIdx != -1) {
    int prefixEnd = sepIdx + 1;
    while (prefixEnd < m.length && (m.codeUnitAt(prefixEnd) == 32 || m.codeUnitAt(prefixEnd) == 9)) {
      prefixEnd++; // Preserve whitespace
    }
    return '${m.substring(0, prefixEnd)}$_redacted';
  }

  // Fast path for bearer auth spaces
  if (m.toLowerCase().startsWith('bearer')) {
    int prefixEnd = 6;
    while (prefixEnd < m.length && (m.codeUnitAt(prefixEnd) == 32 || m.codeUnitAt(prefixEnd) == 9)) {
      prefixEnd++;
    }
    return '${m.substring(0, prefixEnd)}$_redacted';
  }

  // Valueless redactions (for example, JWT, PEM, email fallback)
  return _redacted;
}

/// Redacts only the credential tier: cookies, authorization headers, bearer
/// tokens, JWTs, private keys, secrets/passwords/tokens/API keys, proof data,
/// proofString, and raw request/response bodies.
///
/// This is the one redaction Builder diagnostic mode does not relax. Builder
/// has no encrypted-event format — event data lands in a plain JSONB column —
/// so a credential that reaches this function's caller is a security
/// incident, not a triage trade-off the way an un-redacted email address is.
/// Call this on every value a Builder event sends in diagnostic mode, even
/// though diagnostic mode is otherwise allowed to carry personal data. Do not
/// remove this call to finish wiring up diagnostic-mode detail; personal data
/// and credentials are two different tiers, and only the first one is meant
/// to unlock under `diag=1`.
String redactCredentials(String message) {
  try {
    return message.replaceAllMapped(_credentialPattern, _replaceSensitiveMatch);
  } catch (_) {
    return message;
  }
}

/// Sanitizes a log message by redacting both tiers: the credential tier (see
/// [redactCredentials]) and personal data (email, phone, and similar direct
/// identifiers). Used for normal-mode logging and events, where both tiers
/// stay redacted.
String sanitizeLogMessage(String message) {
  try {
    final withoutCredentials = message.replaceAllMapped(_credentialPattern, _replaceSensitiveMatch);
    return withoutCredentials.replaceAllMapped(_personalDataPattern, _replaceSensitiveMatch);
  } catch (_) {
    return message;
  }
}
