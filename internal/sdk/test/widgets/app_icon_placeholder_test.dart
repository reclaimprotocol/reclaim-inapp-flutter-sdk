import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reclaim_inapp_sdk/src/widgets/icon.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

void main() {
  group('AppIconPlaceholder', () {
    testWidgets('shows the first letter of the app name', (tester) async {
      await tester.pumpWidget(_wrap(const AppIconPlaceholder(appName: ' acme corp', size: 70)));

      expect(find.text('A'), findsOneWidget);
      expect(find.byIcon(Icons.apps_rounded), findsNothing);
      expect(tester.getSize(find.byType(AppIconPlaceholder)), const Size.square(70));
    });

    testWidgets('shows a generic icon when the app has no name', (tester) async {
      await tester.pumpWidget(_wrap(const AppIconPlaceholder(appName: '', size: 70)));

      expect(find.byIcon(Icons.apps_rounded), findsOneWidget);
      expect(find.bySemanticsLabel('App'), findsOneWidget);
    });
  });
}
