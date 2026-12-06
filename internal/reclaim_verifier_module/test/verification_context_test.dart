import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim_verifier_module/reclaim_verifier_module.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Created outside testWidgets' fake-async zone: the SDK starts a periodic
  // diagnostic-log timer that would otherwise be reported as pending.
  late ReclaimModuleExternalApi api;
  setUpAll(() => api = ReclaimModuleExternalApi());
  tearDownAll(() => api.dispose());

  // A host can call startVerification before the module's UI builds its first
  // frame, for example while Android's ReclaimActivity is still attaching its
  // view. https://github.com/reclaimprotocol/reclaim-inapp-reactnative-sdk/issues/63
  testWidgets('waits for the verification context, then times out', (tester) async {
    ReclaimApiVerificationResponse? response;
    Object? error;
    api
        .startVerification(
          ReclaimApiVerificationRequest(
            appId: 'app-id',
            providerId: 'provider-id',
            secret: 'secret',
            signature: '',
            timestamp: null,
            context: '',
            sessionId: '',
            parameters: const {},
            providerVersion: null,
          ),
        )
        .then<void>((value) => response = value, onError: (Object e) => error = e);

    await tester.pump(const Duration(seconds: 29));
    expect(error, isNull);
    expect(response, isNull, reason: 'The verification must wait for setVerificationContext.');

    await tester.pump(const Duration(seconds: 2));
    expect(error, isNull);
    expect(response?.exception?.message, contains('was not set within 30 seconds'));
  });
}
