import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim_inapp_sdk/src/logging/data/log.dart';
import 'package:reclaim_inapp_sdk/src/logging/logging.dart';

void main() {
  late Logger logger;
  late List<LogRecord> records;
  late int summaryBuilds;
  late int detailBuilds;

  setUp(() {
    hierarchicalLoggingEnabled = true;
    records = [];
    summaryBuilds = 0;
    detailBuilds = 0;
    logger = Logger('info_or_finest_test.${DateTime.now().microsecondsSinceEpoch}');
    logger.onRecord.listen(records.add);
  });

  String summary() {
    summaryBuilds++;
    return 'summary';
  }

  String detail() {
    detailBuilds++;
    return 'detail';
  }

  test('logs the summary at INFO on the default log level', () {
    logger.level = Level.INFO;
    logger.infoOrFinest(summary, detail);

    expect(records, hasLength(1), reason: 'exactly one record, never both');
    expect(records.single.level, Level.INFO);
    expect(records.single.message, 'summary');
    expect(detailBuilds, 0, reason: 'the full payload must not be built on the default level');
    expect(summaryBuilds, 1);
  });

  test('logs the detail at FINEST in troubleshooting mode', () {
    logger.level = Level.ALL;
    logger.infoOrFinest(summary, detail);

    expect(records, hasLength(1), reason: 'exactly one record, never both');
    expect(records.single.level, Level.FINEST);
    expect(records.single.message, 'detail');
    expect(summaryBuilds, 0, reason: 'the summary is wasted work when the detail is kept');
    expect(detailBuilds, 1);
  });

  test('the FINEST record is verbose, so it is neither capped nor redacted', () {
    logger.level = Level.ALL;
    logger.infoOrFinest(summary, detail);
    expect(LogEntry.isVerboseLevel(records.single.level), isTrue);
  });

  test('the INFO record is not verbose, so it is capped and redacted', () {
    logger.level = Level.INFO;
    logger.infoOrFinest(summary, detail);
    expect(LogEntry.isVerboseLevel(records.single.level), isFalse);
  });

  test('honours a custom summary level', () {
    logger.level = Level.INFO;
    logger.infoOrFinest(summary, detail, level: Level.SEVERE);
    expect(records.single.level, Level.SEVERE);
    expect(records.single.message, 'summary');
  });

  test('emits a record at an intermediate level rather than nothing', () {
    // FINEST is dropped at a FINE threshold. Gating on isDebugging instead of
    // isLoggable would log the detail into the void and emit nothing at all.
    logger.level = Level.FINE;
    logger.infoOrFinest(summary, detail);

    expect(records, hasLength(1), reason: 'must never swallow the record entirely');
    expect(records.single.level, Level.INFO);
    expect(records.single.message, 'summary');
  });
}
