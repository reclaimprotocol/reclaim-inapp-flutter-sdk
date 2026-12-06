import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim_inapp_sdk/reclaim_inapp_sdk.dart';

void main() {
  group('ReclaimVerificationLink', () {
    test('selects Builder only for api=2', () {
      final link = ReclaimVerificationLink.fromUri(
        Uri.parse('https://verify.example.test/?sessionId=session-1&api=2&diag=1&redirect_uri=my-app%3A%2F%2Fdone'),
      );

      expect(link.mode, ReclaimVerificationMode.builder);
      expect(link.sessionId, 'session-1');
      expect(link.diagnosticMode, isTrue);
      expect(link.uri.queryParameters['redirect_uri'], 'my-app://done');
    });

    test('ignores diagnostics unless Builder has exact diag=1', () {
      for (final uri in <Uri>[
        Uri.parse('https://verify.example.test/?api=2&sessionId=session-1'),
        Uri.parse('https://verify.example.test/?api=2&sessionId=session-1&diag=true'),
        Uri.parse('https://verify.example.test/?template=%7B%7D&diag=1'),
      ]) {
        expect(ReclaimVerificationLink.fromUri(uri).diagnosticMode, isFalse);
      }
    });

    test('keeps missing and unknown api values on legacy mode', () {
      for (final uri in <Uri>[
        Uri.parse('https://verify.example.test/?template=%7B%7D'),
        Uri.parse('https://verify.example.test/?api=1&template=%7B%7D'),
        Uri.parse('https://verify.example.test/?api=builder&template=%7B%7D'),
      ]) {
        expect(ReclaimVerificationLink.fromUri(uri).mode, ReclaimVerificationMode.legacy);
      }
    });

    test('rejects an incomplete Builder link instead of falling back', () {
      expect(
        () => ReclaimVerificationLink.fromUri(Uri.parse('https://verify.example.test/?api=2')),
        throwsFormatException,
      );
    });
  });
}
