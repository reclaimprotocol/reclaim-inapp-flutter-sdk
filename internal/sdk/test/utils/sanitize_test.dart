import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim_inapp_sdk/src/utils/sanitize.dart';

void main() {
  group('sanitize', () {
    test('ensureMap', () {
      expect(ensureMap<String, String>({'a': 'b'}), const <String, String>{'a': 'b'});
      expect(ensureMap<String, String>({'a': 'b', 'c': 'd'}), const <String, String>{'a': 'b', 'c': 'd'});
      expect(ensureMap<String, String>({'a': 'b', 'c': 'd'}), const <String, String>{'a': 'b', 'c': 'd'});
    });
  });

  group('sanitizeLogMessage', () {
    test('returns empty string unchanged', () {
      expect(sanitizeLogMessage(''), '');
    });

    test('passes through string with no sensitive data', () {
      const input = 'INFO: Request completed successfully in 42ms';
      expect(sanitizeLogMessage(input), input);
    });

    test('redacts single-value Cookie header', () {
      const input = 'Cookie: session=abc123';
      expect(sanitizeLogMessage(input), 'Cookie: [REDACTED]');
    });

    test('redacts multi-value Cookie header (entire line)', () {
      const input = 'Cookie: session=abc123; auth=secret456; tracking_id=789';
      expect(sanitizeLogMessage(input), 'Cookie: [REDACTED]');
    });

    test('redacts Set-Cookie header (value only, preserves attributes)', () {
      const input = 'Set-Cookie: session=abc123; Path=/; HttpOnly';
      expect(sanitizeLogMessage(input), 'Set-Cookie: [REDACTED]; Path=/; HttpOnly');
    });

    test('redacts Authorization header', () {
      const input = 'authorization: Basic dXNlcjpwYXNz';
      expect(sanitizeLogMessage(input), 'authorization: [REDACTED]');
    });

    test('redacts Bearer token', () {
      const input = 'Bearer eyJhbGciOiJIUzI1NiJ9.test.sig';
      expect(sanitizeLogMessage(input), 'Bearer [REDACTED]');
    });

    test('redacts JWT token', () {
      const input =
          'Found token eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.dozjgNryP4J3jVmNHl0w5N_XgL0n3I9PlFUP0THsR8U in response';
      final result = sanitizeLogMessage(input);
      expect(result, contains('[REDACTED]'));
      expect(result, isNot(contains('eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9')));
    });

    test('redacts generic secret/password/token fields', () {
      expect(sanitizeLogMessage('secret=mysecretvalue'), 'secret=[REDACTED]');
      expect(sanitizeLogMessage('password: hunter2'), 'password: [REDACTED]');
      expect(sanitizeLogMessage('token=abc123def'), 'token=[REDACTED]');
      expect(sanitizeLogMessage('api_key: sk-12345'), 'api_key: [REDACTED]');
      expect(sanitizeLogMessage('client_secret=xyzzy'), 'client_secret=[REDACTED]');
    });

    test('redacts proof and proofString fields', () {
      expect(sanitizeLogMessage('proof: 0xdeadbeef'), 'proof: [REDACTED]');
      expect(sanitizeLogMessage('proofString=longbase64data'), 'proofString=[REDACTED]');
    });

    test('redacts requestBody/responseBody/payload/body fields', () {
      expect(sanitizeLogMessage('requestBody: {"user":"test"}'), 'requestBody: [REDACTED]');
      expect(sanitizeLogMessage('responseBody=encrypted_data'), 'responseBody=[REDACTED]');
      expect(sanitizeLogMessage('payload: sensitive_content'), 'payload: [REDACTED]');
      expect(sanitizeLogMessage('body: raw_data'), 'body: [REDACTED]');
    });

    test('redacts email addresses', () {
      const input = 'User logged in: user@example.com from 192.168.1.1';
      final result = sanitizeLogMessage(input);
      expect(result, contains('[REDACTED]'));
      expect(result, isNot(contains('user@example.com')));
    });

    test('redacts PEM private key', () {
      const input = 'Key found: -----BEGIN PRIVATE KEY-----\nMIIBVAIBADANBg\n-----END PRIVATE KEY-----';
      final result = sanitizeLogMessage(input);
      expect(result, isNot(contains('MIIBVAIBADANBg')));
      expect(result, contains('[REDACTED]'));
    });

    test('redacts keys carrying a prefix', () {
      // The pattern is word-boundary anchored for speed; a short leading run is
      // still allowed so prefixed key names keep getting redacted.
      expect(sanitizeLogMessage('access_token=ya29.abcdef'), 'access_token=[REDACTED]');
      expect(sanitizeLogMessage('refresh_token: rt_9988'), 'refresh_token: [REDACTED]');
      expect(sanitizeLogMessage('user_email=foo%40bar.com'), 'user_email=[REDACTED]');
      expect(sanitizeLogMessage('userEmail=foo%40bar.com'), 'userEmail=[REDACTED]');
      expect(sanitizeLogMessage('x-card-number=4111111111111111'), 'x-card-number=[REDACTED]');
      expect(sanitizeLogMessage('billingAccountNumber=12345'), 'billingAccountNumber=[REDACTED]');
    });

    test('redacts PII query params in a url', () {
      final result = sanitizeLogMessage('url=https://api.x.com/v2/me?email=foo%40bar.com&phone=9998887777 method=GET');
      expect(result, isNot(contains('foo%40bar.com')));
      expect(result, isNot(contains('9998887777')));
      expect(result, contains('https://api.x.com/v2/me?email='));
    });

    test('stays linear on a large clean payload', () {
      // Guards the word-boundary anchoring: before it, a 200KB provider payload
      // took ~360ms on the UI isolate per log record.
      final input = List.filled(20000, 'lorem ipsum dolor ').join();
      final sw = Stopwatch()..start();
      final result = sanitizeLogMessage(input);
      sw.stop();
      expect(result, input);
      expect(sw.elapsedMilliseconds, lessThan(500));
    });

    test('redacts multiple sensitive patterns in one string', () {
      const input = 'Cookie: session=abc; Authorization: Bearer tk_123; user@test.com sent password=hunter2';
      final result = sanitizeLogMessage(input);
      expect(result, isNot(contains('session=abc')));
      expect(result, isNot(contains('tk_123')));
      expect(result, isNot(contains('user@test.com')));
      expect(result, isNot(contains('hunter2')));
    });
  });

  group('redactCredentials', () {
    test('redacts cookies, authorization headers, bearer tokens, and secrets', () {
      expect(redactCredentials('Cookie: session=abc123'), 'Cookie: [REDACTED]');
      expect(redactCredentials('authorization: Basic dXNlcjpwYXNz'), 'authorization: [REDACTED]');
      expect(redactCredentials('Bearer eyJhbGciOiJIUzI1NiJ9.test.sig'), 'Bearer [REDACTED]');
      expect(redactCredentials('api_key: sk-12345'), 'api_key: [REDACTED]');
      expect(redactCredentials('password: hunter2'), 'password: [REDACTED]');
    });

    test('redacts raw request/response bodies', () {
      expect(redactCredentials('responseBody=encrypted_data'), 'responseBody=[REDACTED]');
    });

    test('leaves personal data untouched, unlike sanitizeLogMessage', () {
      const input = 'User logged in: user@example.com, phone=9998887777';
      final result = redactCredentials(input);
      expect(result, contains('user@example.com'));
      expect(result, contains('phone=9998887777'));
    });
  });
}
