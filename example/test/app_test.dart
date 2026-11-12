import 'package:material_ui/material_ui.dart';
import 'package:flutter_logging_service/flutter_logging_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screenshot_harness.dart';

Finder get filterField => find.byType(TextField);

void main() {
  testWidgets('example viewer renders chrome, session, and seeded logs', (
    tester,
  ) async {
    await pumpExampleApp(tester);

    expect(find.text('Siglat'), findsOneWidget);
    expect(find.text('Sample logs'), findsOneWidget);
    expect(find.text('New session'), findsOneWidget);
    expect(find.textContaining('Session:'), findsOneWidget);
    expect(find.textContaining('User signed in'), findsOneWidget);
    expect(find.textContaining('[EMAIL]'), findsOneWidget);
    final masked = LoggingService.bufferedRecords.map((r) => r.maskedMessage);
    expect(masked, anyElement(contains('[EMAIL]')));
    expect(masked, anyElement(contains('[HIDDEN]')));
    expect(masked, anyElement(contains('password=[REDACTED]')));
    expect(masked, isNot(anyElement(contains('hunter2'))));
    expect(masked, isNot(anyElement(contains('super-secret'))));
  });

  testWidgets('Arabic chrome and RTL title', (tester) async {
    await pumpExampleApp(tester, language: 'ar');

    expect(find.text('سجلات'), findsOneWidget);
    expect(find.text('سجلات تجريبية'), findsOneWidget);
    expect(find.text('جلسة جديدة'), findsOneWidget);
    expect(find.textContaining('الجلسة:'), findsOneWidget);
    expect(find.textContaining('User signed in'), findsOneWidget);
  });

  testWidgets('filter bar hides misses and shows empty state', (tester) async {
    await pumpExampleApp(tester);

    expect(find.text('Filter…'), findsOneWidget);

    await tester.enterText(filterField, 'zzzznotfound');
    await tester.pumpAndSettle();
    expect(find.text('No log entries'), findsOneWidget);
    expect(find.textContaining('User signed in'), findsNothing);

    await tester.enterText(filterField, '');
    await tester.pumpAndSettle();
    expect(find.textContaining('User signed in'), findsOneWidget);
    expect(find.text('No log entries'), findsNothing);
  });

  testWidgets('layout toggle switches mobile stack to desktop split', (
    tester,
  ) async {
    await pumpExampleApp(tester);
    expect(find.byKey(const ValueKey('desktop_sidebar')), findsNothing);
    expect(find.text('Sample logs'), findsOneWidget);

    tester.view.physicalSize = const Size(2400, 1600);
    tester.view.devicePixelRatio = 2;
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('layout_toggle')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('desktop_sidebar')), findsOneWidget);
    expect(find.text('Sample logs'), findsOneWidget);
    expect(find.textContaining('User signed in'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('layout_toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('desktop_sidebar')), findsNothing);
  });

  testWidgets('phone frame wraps the viewer on a wide mobile host', (
    tester,
  ) async {
    await pumpExampleApp(tester);
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 2;
    await tester.pumpAndSettle();

    expect(find.byType(FittedBox), findsOneWidget);
    expect(find.text('Siglat'), findsOneWidget);
    expect(find.text('Sample logs'), findsOneWidget);
    expect(find.textContaining('User signed in'), findsOneWidget);
  });

  testWidgets('language menu rebuilds chrome without dropping logs', (
    tester,
  ) async {
    await pumpExampleApp(tester);
    expect(find.text('Siglat'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('language_toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('language_menu')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('language_option_ar')));
    await tester.pumpAndSettle();

    expect(find.text('سجلات'), findsOneWidget);
    expect(find.text('Siglat'), findsNothing);
    expect(find.textContaining('User signed in'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('language_toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language_option_en')));
    await tester.pumpAndSettle();
    expect(find.text('Siglat'), findsOneWidget);
  });

  testWidgets('emit, session, and clear update the viewer', (tester) async {
    await pumpExampleApp(tester);

    await tester.tap(find.byKey(const ValueKey('emit_logs')));
    await tester.pumpAndSettle();
    expect(find.text('Wrote sample logs'), findsOneWidget);
    expect(
      find.textContaining('mixin trail from SyncRepository'),
      findsWidgets,
    );
    expect(find.textContaining('static Log helper'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('new_session')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Started'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('clear_logs')));
    await tester.pumpAndSettle();
    expect(find.text('Logs cleared'), findsOneWidget);
    expect(find.text('No log entries'), findsOneWidget);
    expect(find.textContaining('User signed in'), findsNothing);
  });
}
