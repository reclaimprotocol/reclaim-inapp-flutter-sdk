import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:logging/logging.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:reclaim_tee_operator_flutter/reclaim_tee_operator_flutter.dart'
    show BackgroundWorker, ReceivePort, Runnable, SendPort, WorkerManager;

import '../../attestor.dart';
import '../build_env.dart';
import '../data/identity.dart';
import '../overrides/overrides.dart';
import '../services/logging.dart';
import '../services/preferences/preference.dart';
import '../utils/sanitize.dart';
import 'data/log.dart';
import 'event_type.dart';

export 'package:logging/logging.dart';

export 'event_type.dart';

bool metadataLoggingEnabled = false;

/// The logger used throughout the SDK.
final Logger logging = _createSdkLogger();

typedef ThrowErrorCallback = Exception Function();

class LevelWithEvent extends Level {
  final LogEventType eventType;
  final Level level;
  final Map<String, Object?>? metadata;

  LevelWithEvent(this.level, this.eventType, {Map<String, Object?>? metadata})
    : metadata = metadataLoggingEnabled ? metadata : null,
      super(level.name, level.value);
}

extension LevelExtension on Level {
  LevelWithEvent withEvent(LogEventType eventType, {Map<String, Object?>? metadata}) {
    return LevelWithEvent(this, eventType, metadata: metadata);
  }
}

extension LoggerExtension on Logger {
  /// Creates a child [Logger] whose full name appends [name] to this
  /// logger's full name.
  Logger child(String name) {
    return Logger('$fullName.$name');
  }

  void debug(Object? message, [Level? level]) {
    final canUseInfo = kDebugMode || (!kIsWeb && BuildEnv.IS_FLUTTER_TEST);
    log(canUseInfo ? Level.INFO : (level ?? Level.FINEST), message);
  }

  /// Logs a record tagged with an event type.
  ///
  /// ```dart
  /// log.event(Level.INFO.withEvent(LogEventType.VERIFICATION_FLOW_STARTED), 'message');
  /// ```
  void event(LevelWithEvent levelEvent, Object? message, [Object? error, StackTrace? stackTrace]) =>
      log(levelEvent, message, error, stackTrace);

  bool get isDebugging => level < Level.INFO || kDebugMode;

  /// Emits exactly one record for information that is worth having by default
  /// but unsafe or too large to ship in full.
  ///
  /// - When verbose records are actually being kept (troubleshooting mode),
  ///   logs [detail] at [Level.FINEST]: untruncated and unredacted, because a
  ///   record at that level only exists because the user asked for it.
  /// - Otherwise logs [summary] at [level] (INFO by default), where it is
  ///   capped and redacted by the pipeline.
  ///
  /// Never both, so nothing is logged twice.
  ///
  /// Both arguments are callbacks so the cost of the branch that is not taken
  /// is never paid — building the full payload is skipped entirely on the
  /// default log level.
  ///
  /// The gate is [isLoggable], not [isDebugging]: a debug build sitting at the
  /// INFO threshold reports `isDebugging == true` while FINEST records are
  /// still being dropped, which would log the detail into the void and emit
  /// nothing at all.
  void infoOrFinest(Object? Function() summary, Object? Function() detail, {Level level = Level.INFO}) {
    if (isLoggable(Level.FINEST)) {
      log(Level.FINEST, detail);
    } else {
      log(level, summary);
    }
  }

  /// Redacts sensitive values in [content] before it becomes part of a log
  /// message.
  ///
  /// [content] is truncated first: the record is capped at the same length
  /// further down the pipeline anyway (see [LogEntry.truncateLogString]), and
  /// redaction cost is linear in the input, so an unbounded provider payload
  /// would otherwise scan megabytes on the UI isolate for output that gets
  /// thrown away.
  String wrapPII(String content) {
    if (isDebugging) return content;
    return sanitizeLogMessage(LogEntry.truncateLogString(content));
  }

  String wrapPIIUri(Uri? content) {
    if (content == null) return 'null';
    return isDebugging ? content.toString() : sanitizeLogMessage(content.replace(queryParameters: {}).toString());
  }
}

Logger _createSdkLogger() {
  WidgetsFlutterBinding.ensureInitialized();

  hierarchicalLoggingEnabled = true;

  // don't use logging inside this function, use l instead
  final l = Logger('reclaim_inapp_sdk');

  l.onRecord.listen(_onLoggingLogRecord);

  if (BuildEnv.IS_FLUTTER_TEST) {
    l.level = Level.ALL;
  } else {
    unawaited(
      _logLevelPreference.value.then((value) async {
        final effectiveLevel = await () async {
          try {
            final getLevel = ReclaimOverrides.logsConsumer?.levelChangeHandler?.getLevel;
            if (getLevel != null) {
              return await getLevel();
            }
          } catch (e, s) {
            logging.severe('Failed to get effective log level', e, s);
          }
          return value ?? Level.INFO;
        }();
        l.level = effectiveLevel;
        _onLoggingLogLevelChanged(effectiveLevel);
        l.onLevelChanged.listen(_onLoggingLogLevelChanged);
      }),
    );
  }

  final platformDispatcherLogger = l.child('PlatformDispatcher');
  final previousPlatformDispatcherErrorHandler = PlatformDispatcher.instance.onError;
  // log unhandled errors
  PlatformDispatcher.instance.onError = (e, s) {
    platformDispatcherLogger.severe('Failed', e, s);
    final previousHandler = previousPlatformDispatcherErrorHandler;
    if (previousHandler != null) {
      return previousHandler(e, s);
    }
    return true;
  };

  final flutterErrorLogger = l.child('FlutterError');
  final previousFlutterErrorHandler = FlutterError.onError;
  FlutterError.onError = (error) {
    flutterErrorLogger.warning(error.toString(), error.exception, error.stack);
    previousFlutterErrorHandler?.call(error);
  };

  // an always alive periodic timer
  _uploadDiagnosticLogsPeriodic();

  return l;
}

Future<bool> _canAppSeeConsoleLogs() async {
  if (BuildEnv.IS_FLUTTER_TEST) {
    return true;
  }

  final packageInfo = await PackageInfo.fromPlatform();
  return switch (packageInfo.packageName) {
    'org.reclaimprotocol.app' => true,
    'org.reclaimprotocol.app.clip' => true,
    'com.reclaim.example' => true,
    _ => false,
  };
}

/// A log record reduced to the plain values the upload pipeline needs.
///
/// The error and stack trace are stringified here, as each record arrives,
/// rather than for a whole batch at once on the way out. A large error costs
/// ~20ms to `toString()`, and doing up to [_uploadBatchSize] of them in a
/// single pass blocked the UI thread every 5 seconds — worst exactly when a
/// session is erroring and the buffer is full of them. Spreading the same work
/// one record at a time also lets the buffer hold plain strings instead of
/// pinning whatever the error objects reference.
typedef _BufferLogEntry = ({
  int levelValue,
  String message,
  String loggerName,
  int timeMs,
  int sequenceNumber,
  String? errorStr,
  String? stackTraceStr,
  Map<String, Object?>? metadata,
  String? eventType,
  SessionIdentity? identity,
  int cost,
});

_BufferLogEntry _toBufferEntry(LogRecord record) {
  final level = record.level;
  final errorStr = record.error?.toString();
  final stackTraceStr = record.stackTrace != null
      ? LogEntry.formatStackTrace(stackTrace: record.stackTrace, maxFrames: 20)
      : null;
  return (
    levelValue: level.value,
    message: record.message,
    loggerName: record.loggerName,
    timeMs: record.time.millisecondsSinceEpoch,
    sequenceNumber: record.sequenceNumber,
    errorStr: errorStr,
    stackTraceStr: stackTraceStr,
    metadata: level is LevelWithEvent ? level.metadata : null,
    eventType: level is LevelWithEvent ? level.eventType.name : null,
    identity: SessionIdentity.latest,
    // String.length is a stored field, so this is O(1) — never call toString()
    // here, only measure strings that were built above.
    cost: record.message.length + (errorStr?.length ?? 0) + (stackTraceStr?.length ?? 0),
  );
}

/// Hard cap on buffered records, guarding against a flood of small logs.
const _bufferMaxEntries = 2000;

/// Hard cap on buffered content, guarding against a handful of huge ones.
///
/// Counting records alone could not bound memory: the buffer holds messages
/// verbatim (verbose records are deliberately never truncated), so a provider
/// dumping a 500KB payload per call would reach gigabytes long before the
/// record count came anywhere near [_bufferMaxEntries]. Measured in UTF-16 code
/// units, so the byte footprint is roughly twice this.
const _bufferMaxChars = 8 * 1024 * 1024;

/// Records uploaded per cycle; the rest stay buffered for the next one.
const _uploadBatchSize = 500;

final ListQueue<_BufferLogEntry> _buffer = ListQueue<_BufferLogEntry>();
int _bufferedChars = 0;

void _addToBuffer(_BufferLogEntry entry) {
  _buffer.addLast(entry);
  _bufferedChars += entry.cost;
  // ListQueue.removeFirst is O(1); a List would make this eviction its own
  // source of jank once the buffer is full.
  while (_buffer.isNotEmpty && (_buffer.length > _bufferMaxEntries || _bufferedChars > _bufferMaxChars)) {
    _bufferedChars -= _buffer.removeFirst().cost;
  }
}

@visibleForTesting
int get debugBufferedLogCount => _buffer.length;

@visibleForTesting
int get debugBufferedLogChars => _bufferedChars;

@visibleForTesting
void debugClearLogBuffer() {
  _buffer.clear();
  _bufferedChars = 0;
}

void _onLoggingLogRecord(LogRecord record) async {
  try {
    // Only print logs if not release mode and app is allowed (when not overriden)
    final canPrintLogs =
        (ReclaimOverrides.logsConsumer?.canPrintLogs ?? (!kReleaseMode && await _canAppSeeConsoleLogs()));
    if (canPrintLogs) {
      _onLogsToConsole(record);
    }

    final onRecord = ReclaimOverrides.logsConsumer?.onRecord;
    if (onRecord != null) {
      final entry = LogEntry.fromRecord(
        record,
        SessionIdentity.latest,
        fallbackSessionIdentity: const SessionIdentity(appId: '', providerId: '', sessionId: ''),
      );
      final canHandleLogs = await onRecord(entry);
      if (!canHandleLogs) {
        // the sdk will not use this log record
        return;
      }
    }
    _addToBuffer(_toBufferEntry(record));
  } catch (e, s) {
    debugPrint(e.toString());
    debugPrintStack(stackTrace: s);
  }
}

final Preference<Level?, int> _logLevelPreference = Preference(
  key: 'reclaim_flutter_sdk#log_level',
  transformer: ValueTransformer(
    fromEncodable: (value) {
      if (value is! int) return null;

      for (var level in Level.LEVELS) {
        if (level.value == value) {
          return level;
        }
      }
      return Level(value.toString(), value);
    },
    toEncodable: (value) {
      return value?.value;
    },
  ),
);

bool? _oldIsDebug;
void _onLoggingLogLevelChanged(Level? level) async {
  final setLevel = ReclaimOverrides.logsConsumer?.levelChangeHandler?.onLevelChanged;
  if (setLevel != null) {
    setLevel(level);
  } else {
    _logLevelPreference.setValue(level);
  }

  final isDebug = level != null && level < Level.INFO;
  if (isDebug != _oldIsDebug) {
    _oldIsDebug = isDebug;
    final attestorCoreLogLevel = isDebug ? 'debug' : 'info';
    Attestor.instance.setAttestorDebugLevel(attestorCoreLogLevel);
  }
}

const Duration _diagnosticLogUploadInterval = Duration(seconds: 5);
Timer? diagnosticLogUploadTimer;

// global private variable to keep the http connection alive
final _loggingService = DiagnosticLogging();

/// Runs [_processLogsInBackground] on a long-lived worker isolate.
///
/// IMPORTANT: nothing reachable from here may log through a [Logger]. The
/// worker forwards every record it emits back to the root isolate, where it is
/// re-logged — which would put it straight back into the buffer this code is
/// draining, and each upload would then produce the logs for the next one. Use
/// [debugPrintThrottled] instead, as [_processLogsInBackground] does.
class _LogProcessingRunnable extends Runnable<Map<String, dynamic>, List<LogEntry>> {
  const _LogProcessingRunnable();

  @override
  Future<List<LogEntry>> call(
    Map<String, dynamic> input, {
    required String debugLabel,
    required ReceivePort receivePort,
    required SendPort sendPort,
  }) async {
    return _processLogsInBackground(input);
  }
}

Future<BackgroundWorker<Map<String, dynamic>, List<LogEntry>>>? _logProcessingWorkerFuture;

/// How many times a log-processing worker isolate has been spawned.
///
/// One spawn should serve the whole process. A climbing count means the worker
/// keeps dying and being replaced, which is the cost `compute()` used to pay on
/// every single batch.
@visibleForTesting
int debugLogProcessingWorkerSpawnCount = 0;

/// How many batches were processed on the root isolate because the worker was
/// unavailable. In production this must stay at 0 — every increment is a batch
/// whose truncation, redaction and json work ran on the UI thread.
@visibleForTesting
int debugLogProcessingFallbackCount = 0;

Future<BackgroundWorker<Map<String, dynamic>, List<LogEntry>>> _spawnLogProcessingWorker() async {
  final worker = await const WorkerManager(_LogProcessingRunnable())
      .createWorker(debugLabel: 'ReclaimDiagnosticLogProcessor');
  debugLogProcessingWorkerSpawnCount++;
  return worker;
}

/// Processes a batch off the root isolate.
///
/// Uses one worker isolate for the lifetime of the process. `compute()` used to
/// do this, but it spawns and tears down a fresh isolate on every call — every
/// 5 seconds, for as long as the app is alive.
Future<List<LogEntry>> _processLogsOffRootIsolate(Map<String, dynamic> payload) async {
  try {
    final worker = await (_logProcessingWorkerFuture ??= _spawnLogProcessingWorker());
    return await worker.executeInBackground(payload, timeout: _diagnosticLogProcessingTimeout);
  } catch (e, s) {
    // A worker needs a root isolate token, which is absent under flutter test
    // and can fail on a constrained device. Falling back keeps diagnostics
    // working; it costs main-isolate time, so drop the handle and retry the
    // spawn on the next cycle rather than staying degraded forever.
    _logProcessingWorkerFuture = null;
    debugLogProcessingFallbackCount++;
    debugPrintThrottled('Diagnostic log worker unavailable, processing inline: $e');
    debugPrintStack(stackTrace: s);
    return _processLogsInBackground(payload);
  }
}

const _diagnosticLogProcessingTimeout = Duration(seconds: 30);

List<LogEntry> _processLogsInBackground(Map<String, dynamic> params) {
  final List<dynamic> rawLogs = params['logs'];
  final Map<String, dynamic> fallbackJson = params['fallbackIdentity'];
  final fallbackIdentity = SessionIdentity(
    appId: fallbackJson['appId'] as String? ?? '',
    providerId: fallbackJson['providerId'] as String? ?? '',
    sessionId: fallbackJson['sessionId'] as String? ?? '',
  );

  final List<LogEntry> entries = [];
  for (final raw in rawLogs) {
    try {
      final rawIdentity = raw['identity'] as Map<String, dynamic>?;
      SessionIdentity? identity;
      if (rawIdentity != null) {
        identity = SessionIdentity(
          appId: rawIdentity['appId'] as String? ?? '',
          providerId: rawIdentity['providerId'] as String? ?? '',
          sessionId: rawIdentity['sessionId'] as String? ?? '',
        );
      }

      final int safeLength = 2000;
      final int levelValue = raw['levelValue'] as int;
      // Verbose records only exist in troubleshooting mode, so they are kept
      // whole and unredacted. See [LogEntry.isVerboseLevelValue].
      final isVerbose = LogEntry.isVerboseLevelValue(levelValue);

      final message = LogEntry.truncateLogString(raw['message'] as String, skip: isVerbose, maxLength: safeLength);
      final logLineBuffer = StringBuffer(message);

      final errorStr = raw['errorStr'] as String?;
      if (errorStr != null) {
        logLineBuffer.write('\n');
        logLineBuffer.writeln(LogEntry.truncateLogString(errorStr, skip: isVerbose, maxLength: safeLength));
        final stackTraceStr = raw['stackTraceStr'] as String?;
        if (stackTraceStr != null) {
          logLineBuffer.write('\n');
          logLineBuffer.writeln(LogEntry.truncateLogString(stackTraceStr, skip: isVerbose, maxLength: safeLength));
        }
      }

      final messageToSanitize = logLineBuffer.toString();
      final logLine = isVerbose ? messageToSanitize : sanitizeLogMessage(messageToSanitize);

      LogEventType? eventType;
      final eventTypeStr = raw['eventType'] as String?;
      if (eventTypeStr != null) {
        eventType = LogEventType.values.firstWhere((e) => e.name == eventTypeStr, orElse: () => LogEventType.UNKNOWN);
      }

      entries.add(
        LogEntry(
          sessionIdentity: fallbackIdentity.merge(identity),
          logLine: logLine,
          sequence: raw['sequenceNumber'] as int,
          type: raw['loggerName'] as String,
          eventType: eventType,
          metadata: raw['metadata'] as Map<String, Object?>?,
          time: DateTime.fromMillisecondsSinceEpoch(raw['timeMs'] as int),
          logLevel: LogEntryLogLevel.fromLoggingLevel(Level('temp', levelValue)),
        ),
      );
    } catch (e, s) {
      debugPrintThrottled(e.toString());
      debugPrintStack(stackTrace: s);
    }
  }
  return entries;
}

Future<void> uploadDiagnosticLogs({SessionIdentity? sessionIdentityFallack}) async {
  final SessionIdentity identity;
  SessionIdentity? latest = SessionIdentity.latest;
  if (latest == null || latest.sessionId.isEmpty) {
    final fallback = sessionIdentityFallack;
    if (fallback == null) {
      // wait for session id to get generated
      return;
    }
    // use the fallback session identity if available
    identity = fallback;
  } else {
    identity = latest;
  }

  if (_buffer.isEmpty) {
    // no logs to upload
    return;
  }

  // Take the oldest entries and leave the rest buffered for the next cycle,
  // bounding the payload so a large batch cannot stall the json encoding. The
  // deferred entries keep their order — the previous version popped the newest
  // off the end and pushed them back, which reversed them.
  final logs = <_BufferLogEntry>[];
  while (logs.length < _uploadBatchSize && _buffer.isNotEmpty) {
    final entry = _buffer.removeFirst();
    _bufferedChars -= entry.cost;
    logs.add(entry);
  }

  try {
    // Plain values only — the expensive stringification already happened in
    // [_toBufferEntry], one record at a time, as each was logged.
    final rawLogs = logs.map((e) {
      return {
        'levelValue': e.levelValue,
        'message': e.message,
        'loggerName': e.loggerName,
        'timeMs': e.timeMs,
        'sequenceNumber': e.sequenceNumber,
        'errorStr': e.errorStr,
        'stackTraceStr': e.stackTraceStr,
        'metadata': e.metadata,
        'eventType': e.eventType,
        'identity': e.identity?.toJson(),
      };
    }).toList();

    final payload = {'logs': rawLogs, 'fallbackIdentity': identity.toJson()};
    assert((payload['logs'] as List).isNotEmpty, 'Logs must not be empty, cannot send 0 logs');

    // Process heavy strings and array mappings on background Isolate! CPU stays idle here.
    final entries = await _processLogsOffRootIsolate(payload);
    // Awaited so batches never overlap. ReclaimHttpClient retries up to 6 times
    // with backoff (~10s), which outlives the 5s upload interval — firing and
    // forgetting here let batches pile up in memory on a flaky network.
    await _loggingService.sendLogs(entries);
  } catch (e, s) {
    logging.severe('Failed to compute background logs', e, s);
  }

  // F-054: Zero buffer contents after upload
  logs.clear();
}

void _uploadDiagnosticLogsPeriodic() async {
  try {
    await uploadDiagnosticLogs();
  } catch (e, s) {
    logging.severe('Failed to upload diagnostic logs', e, s);
    // don't reinsert failed logs in the buffer again. ReclaimHttpClients will have retried on errors.
    // this is why we aren't awaiting to avoid blocking other logs from being uploaded.
  } finally {
    // schedule the next upload
    diagnosticLogUploadTimer = Timer(_diagnosticLogUploadInterval, _uploadDiagnosticLogsPeriodic);
  }
}

final _logDateFormat = DateFormat('hh:mm:ss aa');

void _onLogsToConsole(LogRecord record) {
  final formattedTime = _logDateFormat.format(record.time);

  final label = '$formattedTime ${record.level.name} ${record.loggerName} (${record.sequenceNumber})';

  final isVerbose = LogEntry.isVerboseLevel(record.level);
  String forConsole(String value) {
    final truncated = LogEntry.truncateLogString(value, skip: isVerbose);
    return isVerbose ? truncated : sanitizeLogMessage(truncated);
  }

  debugPrintThrottled('$label ${forConsole(record.message)}'.trim());
  final error = record.error;
  if (error != null) {
    debugPrintThrottled('$label [Error] ${forConsole(error.toString())}');
  }
  if (record.level >= Level.WARNING) {
    debugPrintThrottled(label);
    debugPrintThrottled(LogEntry.formatStackTrace(stackTrace: record.stackTrace, maxFrames: 50));
  }
}
