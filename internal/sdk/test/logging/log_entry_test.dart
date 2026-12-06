import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim_inapp_sdk/src/data/identity.dart';
import 'package:reclaim_inapp_sdk/src/logging/data/log.dart';
import 'package:reclaim_inapp_sdk/src/logging/logging.dart';

const _identity = SessionIdentity(appId: 'app', providerId: 'provider', sessionId: 'session');

LogEntry entryAt(Level level, String message) {
  return LogEntry.fromRecord(LogRecord(level, message, 'test.logger'), _identity, fallbackSessionIdentity: _identity);
}

void main() {
  group('verbose level policy', () {
    test('INFO and above is capped and redacted', () {
      for (final level in [Level.INFO, Level.WARNING, Level.SEVERE]) {
        final entry = entryAt(level, 'a' * 5000);
        expect(entry.logLine.length, lessThan(2100), reason: '$level must be capped');
        expect(entry.logLine, contains('truncated'), reason: '$level must be capped');

        final redacted = entryAt(level, 'password=hunter2');
        expect(redacted.logLine, 'password=[REDACTED]', reason: '$level must be redacted');
      }
    });

    test('FINE and below is kept whole and unredacted', () {
      for (final level in [Level.FINE, Level.FINER, Level.FINEST]) {
        final message = 'a' * 5000;
        expect(entryAt(level, message).logLine, message, reason: '$level must not be capped');
        expect(entryAt(level, 'password=hunter2').logLine, 'password=hunter2', reason: '$level must not be redacted');
      }
    });

    test('CLAIM_CREATION_STARTED is capped at INFO like any other event', () {
      // It used to bypass truncation at every level, which let an unbounded
      // claim input through on the default log level.
      final entry = LogEntry.fromRecord(
        LogRecord(Level.INFO.withEvent(LogEventType.CLAIM_CREATION_STARTED), 'a' * 5000, 'test.logger'),
        _identity,
        fallbackSessionIdentity: _identity,
      );
      expect(entry.eventType, LogEventType.CLAIM_CREATION_STARTED);
      expect(entry.logLine, contains('truncated'));
      expect(entry.logLine.length, lessThan(2100));
    });

    test('level value helper agrees with the level helper', () {
      expect(LogEntry.isVerboseLevelValue(Level.FINE.value), isTrue);
      expect(LogEntry.isVerboseLevelValue(Level.INFO.value), isFalse);
      expect(LogEntry.isVerboseLevel(Level.FINEST), isTrue);
      expect(LogEntry.isVerboseLevel(Level.SEVERE), isFalse);
    });
  });
}
