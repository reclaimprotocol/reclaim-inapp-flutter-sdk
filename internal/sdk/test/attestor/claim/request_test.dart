import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim_inapp_sdk/src/attestor/claim/options.dart';
import 'package:reclaim_inapp_sdk/src/attestor/claim/request.dart';
import 'package:reclaim_inapp_sdk/src/attestor/data/attestor/auth.dart';
import 'package:reclaim_inapp_sdk/src/attestor/data/attestor/binary.dart';

void main() {
  const authorization = AttestorAuthenticationRequest(
    data: {
      'id': 'builder-session',
      'hostWhitelist': ['example.test'],
      'expiresAtS': 1770000000,
    },
    signature: AttestorBinaryData(value: 'c2lnbmF0dXJl'),
  );
  const options = AttestorClaimOptions(attestorAuthenticationRequest: authorization);
  const claim = <String, Object?>{'name': 'http'};

  for (final operationType in [ZKOperationType.snarkJs, ZKOperationType.gnarkRpc]) {
    test('$operationType sends Builder attestor auth as an object', () {
      final request = AttestorClaimRequest.create(operationType: operationType, options: options, request: claim);

      expect(request.message['authRequest'], same(authorization));
    });
  }

  test('native TEE sends Builder attestor auth as legacy base64 JSON', () {
    final request = AttestorClaimRequest.create(
      operationType: ZKOperationType.gnarkTEENative,
      options: options,
      request: claim,
    );
    final encoded = request.message['authRequest'];
    if (encoded is! String) {
      fail('Expected a base64 attestor authentication request');
    }

    expect(json.decode(utf8.decode(base64.decode(encoded))), {
      'data': authorization.data,
      'signature': authorization.signature?.value,
    });
  });

  for (final operationType in ZKOperationType.values) {
    test('$operationType does not send auth when the Builder API has no key', () {
      final request = AttestorClaimRequest.create(
        operationType: operationType,
        options: const AttestorClaimOptions(),
        request: claim,
      );

      expect(request.message, isNot(contains('authRequest')));
    });
  }
}
