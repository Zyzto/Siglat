import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screenshot_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('viewer English light', (tester) async {
    await pumpExampleApp(tester);
    await saveScreenshot(tester, 'viewer-en');
  });

  testWidgets('viewer English dark', (tester) async {
    await pumpExampleApp(tester, themeMode: ThemeMode.dark);
    await saveScreenshot(tester, 'viewer-en-dark');
  });

  testWidgets('viewer Arabic light', (tester) async {
    await pumpExampleApp(tester, language: 'ar');
    await saveScreenshot(tester, 'viewer-ar');
  });

  testWidgets('viewer Arabic dark', (tester) async {
    await pumpExampleApp(tester, language: 'ar', themeMode: ThemeMode.dark);
    await saveScreenshot(tester, 'viewer-ar-dark');
  });

  testWidgets('filter English', (tester) async {
    await pumpExampleApp(tester);
    await tester.enterText(find.byType(TextField), 'error');
    await tester.pumpAndSettle();
    await saveScreenshot(tester, 'filter-en');
  });

  testWidgets('filter Arabic', (tester) async {
    await pumpExampleApp(tester, language: 'ar');
    await tester.enterText(find.byType(TextField), 'error');
    await tester.pumpAndSettle();
    await saveScreenshot(tester, 'filter-ar');
  });
}
