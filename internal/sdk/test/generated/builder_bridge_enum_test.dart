import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim_inapp_sdk/src/generated/builder_bridge_api/api.dart';

void main() {
  test('an event value added by Builder decodes to the unknown case', () {
    final record = VerificationEventRecord.fromJson({
      'id': 1,
      'sessionId': 's',
      'event': 'event_added_later',
      'organizationId': 'o',
      'verificationClientId': 'c',
      'occurredAt': '2026-11-04T00:00:00Z',
      'receivedAt': '2026-11-04T00:00:00Z',
      'createdAt': '2026-11-04T00:00:00Z',
    });
    expect(record?.event, VerificationEvent.unknownDefaultOpenApi);
  });
}
