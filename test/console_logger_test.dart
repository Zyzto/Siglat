import 'package:flutter_logging_service/flutter_logging_service.dart';
import 'package:flutter_logging_service/src/console_logger.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ConsoleLogger', () {
    test('formats ANSI lines per level; warning is blue', () {
      final lines = <String>[];
      final console = ConsoleLogger(
        name: 'App',
        output: lines.add,
        isReleaseMode: () => false,
      );

      console.debug('d');
      console.info('i');
      console.warning('w');
      console.error('e');

      expect(lines, hasLength(4));
      expect(lines[0], contains('\u001b[90m'));
      expect(lines[0], contains('[App] [DEBUG] d'));
      expect(lines[1], contains('\u001b[32m'));
      expect(lines[1], contains('[App] [INFO] i'));
      expect(lines[2], contains('\u001b[34m'));
      expect(lines[2], contains('[App] [WARNING] w'));
      expect(lines[3], contains('\u001b[31m'));
      expect(lines[3], contains('[App] [ERROR] e'));
      for (final line in lines) {
        expect(line, endsWith('\u001b[0m'));
      }
    });

    test('muted in release unless enabledInRelease', () {
      final muted = <String>[];
      ConsoleLogger(
        name: 'App',
        enabledInRelease: false,
        output: muted.add,
        isReleaseMode: () => true,
      ).info('nope');
      expect(muted, isEmpty);

      final allowed = <String>[];
      ConsoleLogger(
        name: 'App',
        enabledInRelease: true,
        output: allowed.add,
        isReleaseMode: () => true,
      ).info('yes');
      expect(allowed.single, contains('[App] [INFO] yes'));
    });

    test('enableConsole false yields no output', () {
      final lines = <String>[];
      ConsoleLogger(
        name: 'App',
        enabled: false,
        output: lines.add,
        isReleaseMode: () => false,
      ).error('x');
      expect(lines, isEmpty);
    });
  });

  group('LoggingService console wiring', () {
    tearDown(() async {
      await LoggingService.dispose();
    });

    test('SEVERE prints as [ERROR] on console', () async {
      final lines = <String>[];
      await LoggingService.init(
        const LoggingConfig(
          appName: 'Hisab',
          enableAggregation: false,
          startNewSession: false,
          enableConsole: true,
        ),
        store: MemoryLogFileStore(),
        console: ConsoleLogger(
          name: 'Hisab',
          output: lines.add,
          isReleaseMode: () => false,
        ),
      );

      LoggingService.severe('crash me');
      await LoggingService.flush();

      expect(
        lines.any((l) => l.contains('[ERROR]') && l.contains('crash me')),
        isTrue,
      );
      expect(lines.any((l) => l.contains('[SEVERE]')), isFalse);

      // File still uses SEVERE
      final file = await LoggingService.getLogContent();
      expect(file, contains('[SEVERE]'));
    });

    test('enableConsole false: ring still works, no console', () async {
      final lines = <String>[];
      await LoggingService.init(
        const LoggingConfig(
          appName: 'Quiet',
          enableAggregation: false,
          startNewSession: false,
          enableConsole: false,
        ),
        store: MemoryLogFileStore(),
        console: ConsoleLogger(
          name: 'Quiet',
          enabled: false,
          output: lines.add,
          isReleaseMode: () => false,
        ),
      );

      LoggingService.info('buffered');
      await LoggingService.flush();
      expect(lines, isEmpty);
      expect(
        LoggingService.bufferedRecords.any((r) => r.message == 'buffered'),
        isTrue,
      );
    });

    test('re-init uses new appName console prefix', () async {
      final lines = <String>[];
      await LoggingService.init(
        const LoggingConfig(
          appName: 'One',
          enableAggregation: false,
          startNewSession: false,
        ),
        store: MemoryLogFileStore(),
        console: ConsoleLogger(
          name: 'One',
          output: lines.add,
          isReleaseMode: () => false,
        ),
      );
      LoggingService.info('a');
      await LoggingService.dispose();

      await LoggingService.init(
        const LoggingConfig(
          appName: 'Two',
          enableAggregation: false,
          startNewSession: false,
        ),
        store: MemoryLogFileStore(),
        console: ConsoleLogger(
          name: 'Two',
          output: lines.add,
          isReleaseMode: () => false,
        ),
      );
      LoggingService.info('b');
      await LoggingService.flush();

      expect(lines.any((l) => l.contains('[One] [INFO]')), isTrue);
      expect(lines.any((l) => l.contains('[Two] [INFO]')), isTrue);
    });

    test('prints component prefix and Error: follow-up line', () async {
      final lines = <String>[];
      await LoggingService.init(
        const LoggingConfig(
          appName: 'Comp',
          enableAggregation: false,
          startNewSession: false,
        ),
        store: MemoryLogFileStore(),
        console: ConsoleLogger(
          name: 'Comp',
          output: lines.add,
          isReleaseMode: () => false,
        ),
      );

      LoggingService.error(
        'failed op',
        component: 'Payments',
        error: Exception('card declined'),
      );
      await LoggingService.flush();

      expect(
        lines.any(
          (l) => l.contains('[Payments] failed op') && l.contains('[ERROR]'),
        ),
        isTrue,
      );
      expect(
        lines.any((l) => l.contains('Error: Exception: card declined')),
        isTrue,
      );
    });
  });
}
