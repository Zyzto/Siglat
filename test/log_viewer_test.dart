import 'package:flutter/material.dart';
import 'package:flutter_logging_service/flutter_logging_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    await LoggingService.dispose();
  });

  Future<void> initWithLogs() async {
    LoggingService.disableFileLogging();
    await LoggingService.init(
      const LoggingConfig(
        appName: 'ViewerApp',
        enableAggregation: false,
        startNewSession: false,
        enableConsole: false,
      ),
      store: MemoryLogFileStore(),
    );
    LoggingService.info('alpha hello');
    LoggingService.warning('beta warn');
    LoggingService.error('gamma err');
    await LoggingService.flush();
  }

  /// Scaffold provides Material + bounded height for [LogViewer] body.
  Widget wrap(Widget child) {
    return MaterialApp(home: Scaffold(body: child));
  }

  testWidgets('seeds from buffer and shows empty label when filtered out',
      (tester) async {
    await initWithLogs();

    await tester.pumpWidget(
      wrap(
        const LogViewer(
          showAppBar: false,
          labels: LogViewerLabels(empty: 'Nothing here'),
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('alpha hello'), findsOneWidget);
    expect(find.textContaining('beta warn'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz-no-match');
    await tester.pump();
    expect(find.text('Nothing here'), findsOneWidget);
  });

  testWidgets('live stream appends new records; Live chip can pause',
      (tester) async {
    await initWithLogs();

    await tester.pumpWidget(wrap(const LogViewer(showAppBar: false)));
    await tester.pump();

    LoggingService.info('live-new');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.textContaining('live-new'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Live'));
    await tester.pumpAndSettle();

    LoggingService.info('after-pause');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('after-pause'), findsNothing);
  });

  testWidgets('level filter hides lower levels', (tester) async {
    await initWithLogs();

    await tester.pumpWidget(wrap(const LogViewer(showAppBar: false)));
    await tester.pump();

    await tester.tap(find.byType(DropdownButton<int?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ERROR+').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('alpha hello'), findsNothing);
    expect(find.textContaining('beta warn'), findsNothing);
    expect(find.textContaining('gamma err'), findsOneWidget);
  });

  testWidgets('clear and copy callbacks; showAppBar false', (tester) async {
    await initWithLogs();

    var cleared = false;
    String? copied;

    await tester.pumpWidget(
      wrap(
        LogViewer(
          showAppBar: false,
          labels: const LogViewerLabels(title: 'HiddenTitle'),
          onClear: () async {
            cleared = true;
          },
          onCopy: (content) async {
            copied = content;
          },
        ),
      ),
    );
    await tester.pump();

    expect(find.text('HiddenTitle'), findsNothing);
    expect(find.byType(AppBar), findsNothing);

    await tester.tap(find.widgetWithText(TextButton, 'Copy'));
    await tester.pumpAndSettle();
    expect(copied, isNotNull);
    expect(copied!, contains('alpha hello'));

    await tester.tap(find.widgetWithText(TextButton, 'Clear'));
    await tester.pumpAndSettle();
    expect(cleared, isTrue);
    expect(find.text('No log entries'), findsOneWidget);
  });

  testWidgets('showAppBar true renders AppBar title', (tester) async {
    await initWithLogs();

    await tester.pumpWidget(
      MaterialApp(
        home: const LogViewer(
          labels: LogViewerLabels(title: 'My Logs'),
        ),
      ),
    );
    await tester.pump();

    expect(find.widgetWithText(AppBar, 'My Logs'), findsOneWidget);
  });

  testWidgets('hosts can localize level filter labels', (tester) async {
    await initWithLogs();

    await tester.pumpWidget(
      wrap(
        const LogViewer(
          showAppBar: false,
          labels: LogViewerLabels(
            allLevels: 'Todos',
            errorPlus: 'ERROR o más',
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byType(DropdownButton<int?>));
    await tester.pumpAndSettle();
    expect(find.text('Todos'), findsWidgets);
    expect(find.text('ERROR o más'), findsOneWidget);
    expect(find.text('ERROR+'), findsNothing);

    await tester.tap(find.text('ERROR o más').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('gamma err'), findsOneWidget);
    expect(find.textContaining('alpha hello'), findsNothing);
  });
}
