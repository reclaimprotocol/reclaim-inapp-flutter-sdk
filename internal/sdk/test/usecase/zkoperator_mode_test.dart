import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim_inapp_sdk/src/usecase/zkoperator.dart';

void main() {
  group('ZkOperatorManager.decideOperatorMode', () {
    test('a Builder session always runs on the TEE operator', () {
      final decision = ZkOperatorManager.decideOperatorMode(
        isBuilderSession: true,
        explicitUseTeeOperator: null,
        featureFlagUseTee: false,
      );

      expect(decision.useTee, isTrue);
      expect(decision.reason, 'builder-mode');
    });

    test('Builder mode outranks a feature flag that disables TEE', () {
      // The flag defaults to false, so a Builder run would otherwise fall back
      // to proxy — a different trust model than the one Builder signs on.
      expect(
        ZkOperatorManager.decideOperatorMode(
          isBuilderSession: true,
          explicitUseTeeOperator: null,
          featureFlagUseTee: false,
        ).useTee,
        isTrue,
      );
    });

    test('Builder mode outranks the manual toggle', () {
      // "Available but off by default" would still leave a route to a proxied
      // Builder verification.
      expect(
        ZkOperatorManager.decideOperatorMode(
          isBuilderSession: true,
          explicitUseTeeOperator: false,
          featureFlagUseTee: false,
        ).useTee,
        isTrue,
      );
    });

    test('legacy sessions keep the toggle, then the flag', () {
      expect(
        ZkOperatorManager.decideOperatorMode(
          isBuilderSession: false,
          explicitUseTeeOperator: false,
          featureFlagUseTee: true,
        ),
        (useTee: false, reason: 'toggle-override'),
      );
      expect(
        ZkOperatorManager.decideOperatorMode(
          isBuilderSession: false,
          explicitUseTeeOperator: null,
          featureFlagUseTee: true,
        ),
        (useTee: true, reason: 'feature-flag'),
      );
      expect(
        ZkOperatorManager.decideOperatorMode(
          isBuilderSession: false,
          explicitUseTeeOperator: null,
          featureFlagUseTee: false,
        ),
        (useTee: false, reason: 'feature-flag'),
      );
    });
  });
}
