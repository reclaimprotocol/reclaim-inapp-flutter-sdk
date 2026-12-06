import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../data/identity.dart';
import '../../utils/sanitize.dart';
import '../logging.dart';

enum LogEntryLogLevel {
  // Failures & Errors
  SEVERE,
  WARNING,
  INFO,
  // Configurations
  CONFIG,
  // Verbose debugging logs
  FINE,
  // PII Logging
  FINER,
  // PII & Extremely Verbose debugging logs
  FINEST;

  factory LogEntryLogLevel.fromLoggingLevel(Level level) {
    if (level.value >= Level.SEVERE.value) {
      return LogEntryLogLevel.SEVERE;
    } else if (level.value >= Level.WARNING.value) {
      return LogEntryLogLevel.WARNING;
    } else if (level.value >= Level.INFO.value) {
      return LogEntryLogLevel.INFO;
    } else if (level.value >= Level.CONFIG.value) {
      return LogEntryLogLevel.CONFIG;
    } else if (level.value >= Level.FINE.value) {
      return LogEntryLogLevel.FINE;
    } else if (level.value >= Level.FINER.value) {
      return LogEntryLogLevel.FINER;
    } else {
      return LogEntryLogLevel.FINEST;
    }
  }

  Level toLevel() {
    switch (this) {
      case LogEntryLogLevel.SEVERE:
        return Level.SEVERE;
      case LogEntryLogLevel.WARNING:
        return Level.WARNING;
      case LogEntryLogLevel.INFO:
        return Level.INFO;
      case LogEntryLogLevel.CONFIG:
        return Level.CONFIG;
      case LogEntryLogLevel.FINE:
        return Level.FINE;
      case LogEntryLogLevel.FINER:
        return Level.FINER;
      case LogEntryLogLevel.FINEST:
        return Level.FINEST;
    }
  }
}

class LogEntry {
  final SessionIdentity sessionIdentity;
  final String logLine;
  final int sequence;
  final DateTime time;
  final String type;
  final LogEntryLogLevel logLevel;
  final Map<String, Object?>? metadata;

  final LogEventType? eventType;

  LogEntry({
    required this.sessionIdentity,
    required this.logLine,
    required this.sequence,
    required this.type,
    required this.eventType,
    required this.metadata,
    required DateTime? time,
    required this.logLevel,
  }) : time = time ?? DateTime.now();

  factory LogEntry.fromRecord(
    LogRecord record,
    SessionIdentity? identity, {
    bool truncateLongerInformation = false,
    required SessionIdentity fallbackSessionIdentity,
  }) {
    final int safeLength = truncateLongerInformation ? 500 : 2000;
    final level = record.level;
    final eventType = level is LevelWithEvent ? level.eventType : null;
    final isVerbose = isVerboseLevel(level);

    final message = truncateLogString(record.message, skip: isVerbose, maxLength: safeLength);
    final logLineBuffer = StringBuffer(message);

    final error = record.error;

    if (error != null) {
      logLineBuffer.write('\n');
      final errorStr = error.toString();
      logLineBuffer.writeln(truncateLogString(errorStr, skip: isVerbose, maxLength: safeLength));
      if (record.stackTrace != null) {
        logLineBuffer.write('\n');
        // Cap stack traces dynamically to prevent unbounded logs
        logLineBuffer.writeln(formatStackTrace(stackTrace: record.stackTrace, maxFrames: 20));
      }
    }

    final messageToSanitize = logLineBuffer.toString();

    return LogEntry(
      sessionIdentity: fallbackSessionIdentity.merge(identity),
      logLine: isVerbose ? messageToSanitize : sanitizeLogMessage(messageToSanitize),
      sequence: record.sequenceNumber,
      type: record.loggerName,
      time: record.time,
      eventType: eventType,
      metadata: level is LevelWithEvent ? level.metadata : null,
      logLevel: LogEntryLogLevel.fromLoggingLevel(record.level),
    );
  }

  Map<String, Object?> toJson() {
    return {
      "logLine": logLine,
      "ts": fromDateTimeToTimeStamp(time),
      "type": type,
      "sessionId": sessionIdentity.sessionId,
      "providerId": sessionIdentity.providerId,
      "appId": sessionIdentity.appId,
      "logLevel": logLevel.name,
      "metadata": json.decode(json.encode(metadata)),
      "eventType": eventType?.name ?? '',
    };
  }

  @visibleForTesting
  static String fromDateTimeToTimeStamp(DateTime dateTime) {
    final ms = dateTime.toUtc().millisecondsSinceEpoch;
    final ts = (ms * 1000000).toString();
    return ts;
  }

  static String formatStackTrace({StackTrace? stackTrace, int? maxFrames}) {
    if (stackTrace == null) {
      stackTrace = StackTrace.current;
    } else {
      stackTrace = FlutterError.demangleStackTrace(stackTrace);
    }
    Iterable<String> lines = stackTrace.toString().trimRight().split('\n');
    if (kIsWeb && lines.isNotEmpty) {
      // Remove extra call to StackTrace.current for web platform.
      // TODO(mushaheed): remove when https://github.com/flutter/flutter/issues/37635 is addressed.
      lines = lines.skipWhile((String line) {
        return line.contains('StackTrace.current') ||
            line.contains('dart-sdk/lib/_internal') ||
            line.contains('logging/logging') ||
            line.contains('package:logging') ||
            line.contains('dart:sdk_internal');
      });
    }
    if (maxFrames != null) {
      lines = lines.take(maxFrames);
    }
    return lines.join('\n');
  }

  /// Whether a record at [level] is verbose, i.e. only exists because the user
  /// turned troubleshooting mode on.
  ///
  /// Verbose records are kept verbatim — full urls, full payloads, no cap — and
  /// are not redacted, because the whole point of turning troubleshooting on is
  /// to see them. Records at INFO and above ship with the default log level, so
  /// they are always capped and redacted.
  static bool isVerboseLevel(Level level) => isVerboseLevelValue(level.value);

  /// [isVerboseLevel] for a raw level value, for use where only the numeric
  /// level survived (e.g. after crossing an isolate boundary).
  static bool isVerboseLevelValue(int levelValue) => levelValue <= Level.FINE.value;

  static String truncateLogString(String message, {bool skip = false, int maxLength = 2000}) {
    message = message.trim();
    if (skip) return message;
    if (message.length > maxLength) {
      return '${message.substring(0, maxLength)}...<truncated ${message.length - maxLength} chars>';
    }
    return message;
  }
}
