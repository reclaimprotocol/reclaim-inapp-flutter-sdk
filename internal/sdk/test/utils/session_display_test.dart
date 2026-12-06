import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim_inapp_sdk/src/utils/session_display.dart';

void main() {
  group('shortSessionId', () {
    test('strips hyphens and keeps only the leading characters of a session id', () {
      expect(shortSessionId('01a09fea-be1e-719b-8948-de94693a4a7a'), '01a09feabe');
    });

    test('leaves an id shorter than the cutoff untouched', () {
      expect(shortSessionId('abc'), 'abc');
    });

    test('leaves an id untouched when it is exactly the cutoff after stripping hyphens', () {
      expect(shortSessionId('01-23-45-6789'), '0123456789');
    });

    test('returns the empty string for the empty string', () {
      expect(shortSessionId(''), '');
    });
  });

  group('isInternalParamKey', () {
    test('hides both session context spellings', () {
      expect(isInternalParamKey('context.reclaimSessionId'), isTrue);
      expect(isInternalParamKey('context_orderId'), isTrue);
    });

    test('keeps parameters the claimant is proving', () {
      expect(isInternalParamKey('username'), isFalse);
      expect(isInternalParamKey('DYNAMIC_GEO'), isFalse);
      // Not a context parameter — only the two prefixes are plumbing.
      expect(isInternalParamKey('contextual'), isFalse);
    });
  });
}
