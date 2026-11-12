import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging_example/catalog.dart';

import 'screenshot_harness.dart';

void main() {
  test('catalog locales share the English key set', () {
    final english = catalogTranslations['en']!;
    expect(english, isNotEmpty);
    for (final locale in catalogLocales) {
      final table = catalogTranslations[locale.code];
      expect(table, isNotNull, reason: locale.code);
      expect(table!.keys.toSet(), english.keys.toSet(), reason: locale.code);
      for (final key in english.keys) {
        expect(table[key], isNot(isEmpty), reason: '${locale.code}.$key');
      }
    }
  });

  testWidgets('Japanese chrome stays localized', (tester) async {
    await pumpExampleApp(tester, language: 'ja');
    expect(find.text('サンプルログ'), findsOneWidget);
    expect(find.text('新しいセッション'), findsOneWidget);
    expect(find.text('絞り込み…'), findsOneWidget);
  });

  testWidgets('Spanish chrome stays localized', (tester) async {
    await pumpExampleApp(tester, language: 'es');
    expect(find.text('Registros de muestra'), findsOneWidget);
    expect(find.text('Nueva sesión'), findsOneWidget);
    expect(find.text('Filtrar…'), findsOneWidget);
  });

  testWidgets('RTL session id stays a left-to-right isolate', (tester) async {
    await pumpExampleApp(tester, language: 'ar');

    expect(find.textContaining('الجلسة:'), findsOneWidget);
    final sessionRow = find.ancestor(
      of: find.byKey(const ValueKey('session_label')),
      matching: find.byType(Row),
    );
    expect(
      find.descendant(
        of: sessionRow,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Directionality &&
              widget.textDirection == TextDirection.ltr,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('language menu options expose native names to semantics', (
    tester,
  ) async {
    await pumpExampleApp(tester);

    await tester.tap(find.byKey(const ValueKey('language_toggle')));
    await tester.pumpAndSettle();

    final option = tester.getSemantics(
      find.byKey(const ValueKey('language_option_ar')),
    );
    expect(option.label, 'العربية, AR');
    expect(option.flagsCollection.isButton, isTrue);
  });
}
