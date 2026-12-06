import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim_inapp_sdk/logging.dart' show startReclaimSdkLogging;
import 'package:reclaim_inapp_sdk/src/logging/logging.dart';

/// Lets the async record handler drain before the buffer is inspected.
Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 50));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    startReclaimSdkLogging();
    logging.level = Level.ALL;
    debugClearLogBuffer();
  });

  tearDown(() {
    debugClearLogBuffer();
    logging.level = Level.INFO;
  });

  test('bounds a flood of small records by count', () async {
    for (var i = 0; i < 2500; i++) {
      logging.info('small record $i');
    }
    await settle();

    expect(debugBufferedLogCount, lessThanOrEqualTo(2000));
    expect(debugBufferedLogCount, greaterThan(1000), reason: 'should retain a useful window');
  });

  test('bounds a handful of huge records by size', () async {
    // The failure the byte budget exists for: verbose records are never
    // truncated, so counting records alone let a few payloads reach gigabytes
    // while the count sat far below the cap.
    final payload = 'z' * 500000; // ~1MB each as UTF-16
    for (var i = 0; i < 40; i++) {
      logging.finest('huge record $i $payload');
    }
    await settle();

    expect(debugBufferedLogCount, lessThan(40), reason: 'oldest huge records must be evicted');
    expect(debugBufferedLogCount, greaterThan(0), reason: 'the newest must be kept');
    expect(
      debugBufferedLogChars,
      lessThanOrEqualTo(8 * 1024 * 1024),
      reason: 'buffered content must stay inside the byte budget',
    );
  });

  test('accounting stays consistent as records are added and evicted', () async {
    final payload = 'y' * 200000;
    for (var i = 0; i < 100; i++) {
      logging.finest(i.isEven ? 'small $i' : 'big $i $payload');
    }
    await settle();

    expect(debugBufferedLogChars, greaterThanOrEqualTo(0), reason: 'the running total must never go negative');
    expect(debugBufferedLogChars, lessThanOrEqualTo(8 * 1024 * 1024));
    if (debugBufferedLogCount == 0) {
      expect(debugBufferedLogChars, 0);
    }
  });

  test('an empty buffer reports zero', () async {
    expect(debugBufferedLogCount, 0);
    expect(debugBufferedLogChars, 0);
  });

  test('errors and stack traces are measured, not just messages', () async {
    debugClearLogBuffer();
    logging.info('plain');
    await settle();
    final plainChars = debugBufferedLogChars;

    debugClearLogBuffer();
    logging.severe('plain', ArgumentError('x' * 100000), StackTrace.current);
    await settle();

    expect(
      debugBufferedLogChars,
      greaterThan(plainChars + 50000),
      reason: 'a large error must count towards the budget, not hide from it',
    );
  });
}
