import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim_inapp_sdk/src/data/create_claim.dart';

void main() {
  group('VerificationCredentials', () {
    test('serializes the attestation type it was built with', () {
      const credentials = VerificationCredentials(
        type: embeddedAttestorType,
        attestorAddress: '0x2448',
        claimSignature: '0xsig',
      );

      expect(credentials.toJson(), {
        'type': 'embedded-attestor',
        'attestor_address': '0x2448',
        'claim_signature': '0xsig',
      });
    });

    test('omits an absent attestation report rather than sending null', () {
      const credentials = VerificationCredentials(
        type: embeddedAttestorType,
        attestorAddress: '0x2448',
        claimSignature: '0xsig',
      );

      expect(credentials.toJson().containsKey('attestation_report'), isFalse);
    });

    test('reads a payload that carries every field', () {
      final credentials = VerificationCredentials.fromJson(const {
        'type': 'embedded-attestor',
        'attestor_address': '0x2448',
        'claim_signature': '0xsig',
        'attestation_report': 'eyJhbGci',
      });

      expect(credentials.type, embeddedAttestorType);
      expect(credentials.attestationReport, 'eyJhbGci');
    });

    test('reads a legacy payload with no type as the embedded attestor', () {
      // Proofs minted before `type` existed must keep loading.
      final credentials = VerificationCredentials.fromJson(const {
        'attestor_address': '0x2448',
        'claim_signature': '0xsig',
      });

      expect(credentials.type, embeddedAttestorType);
    });
  });
}
