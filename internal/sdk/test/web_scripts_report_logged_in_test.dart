import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim_inapp_sdk/reclaim_inapp_sdk.dart' show BuilderRecipeAdapter;
import 'package:reclaim_inapp_sdk/src/web_scripts/scripts/provider_script_environment.dart';

void main() {
  test('provider scripts can report a signed-in user through window.Reclaim', () {
    final script = getProviderScriptEnvironment(
      BuilderRecipeAdapter.toHttpProvider(const {
        'providerId': 'p',
        'initialUrl': 'https://example.test',
        'requests': [],
      }),
      const {},
    );

    expect(script, contains("reportUserLoggedIn: () => {"));
    expect(script, contains("send('reportUserLoggedIn'"));
  });
}
