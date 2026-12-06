import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:uuid/uuid.dart';

import '../constants.dart';
import '../logging/data/log.dart';
import '../utils/http/http.dart';
import 'preferences/preference.dart';
import 'source/source.dart';

class DiagnosticLogging {
  final http.Client client;

  DiagnosticLogging([http.Client? client]) : client = client ?? ReclaimHttpClient();

  static final Preference<String?, String> _deviceLoggingIdPreference = Preference(key: '_DEVICE_LOGGING_ID');

  static Future<String> getDeviceLoggingId() async {
    final id = await _deviceLoggingIdPreference.value;
    if (id != null) {
      return id;
    }
    final newId = const Uuid().v4();
    await _deviceLoggingIdPreference.setValue(newId);
    return newId;
  }

  /// Uploads [entries] to the diagnostics backend.
  ///
  /// Failures are reported with [debugPrint], never through [logging]: this is
  /// the code that drains the log buffer, so logging a failure here appends a
  /// new record to the very buffer that just failed to upload. On a flaky
  /// network that feeds back on itself — every failed batch grows the next one.
  Future<void> sendLogs(List<LogEntry> entries) async {
    if (entries.isEmpty) return;
    try {
      final body = json.encode({
        'logs': entries,
        'source': await getClientSource(),
        'deviceId': await getDeviceLoggingId(),
      });
      final response = await client.post(
        Uri.parse(ReclaimUrls.DIAGNOSTIC_LOGGING),
        headers: {'content-type': 'application/json'},
        body: body,
      );
      if (!response.isSuccess) {
        // Only the shape of the failure — re-encoding and dumping the whole
        // batch here used to cost a second full json.encode of up to ~1MB on
        // the UI isolate for every failed upload.
        debugPrint(
          'Failed to send ${entries.length} logs [${utf8.encode(body).lengthInBytes} B]: '
          '${response.statusCode} ${LogEntry.truncateLogString(response.body, maxLength: 500)}',
        );
      }
    } catch (e) {
      debugPrint('Failed to send ${entries.length} logs: $e');
    }
  }

  void dispose() {
    client.close();
  }
}
