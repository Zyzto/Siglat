import 'dart:io';

import 'package:flutter_logging_service/flutter_logging_service.dart';
import 'package:flutter_logging_service/src/log_file_store_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    await LoggingService.dispose();
  });

  group('getLogContent / GitHub / sizes', () {
    test('getLogContent throws when not initialized', () async {
      expect(() => LoggingService.getLogContent(), throwsA(isA<StateError>()));
    });

    test('formatLogsForGitHub when uninitialized', () async {
      final body = await LoggingService.formatLogsForGitHub('bug report');
      expect(body, contains('bug report'));
      expect(body, contains('_LoggingService not initialized_'));
    });

    test('formatLogsForGitHub uses host labels', () async {
      final body = await LoggingService.formatLogsForGitHub(
        'bug report',
        labels: const GitHubLogLabels(notInitialized: '_servicio no listo_'),
      );
      expect(body, contains('_servicio no listo_'));
    });

    test('memory getLogContent + GitHub include crash and maxLines', () async {
      await LoggingService.init(
        const LoggingConfig(
          appName: 'GhMem',
          enableAggregation: false,
          startNewSession: false,
          enableConsole: false,
          bufferLimit: 50,
        ),
        store: MemoryLogFileStore(),
      );

      for (var i = 0; i < 10; i++) {
        LoggingService.info('line-$i');
      }
      LoggingService.severe('crash-me', error: Exception('x'));
      await LoggingService.flush();

      final content = await LoggingService.getLogContent(maxLines: 3);
      expect(content, contains('=== MAIN LOG ==='));
      expect(content, contains('line-9'));
      expect(content, isNot(contains('line-0')));
      expect(content, contains('=== CRASH LOG ==='));

      final gh = await LoggingService.formatLogsForGitHub('desc');
      expect(gh, contains('desc'));
      expect(gh, contains('### Main Log'));
      expect(gh, contains('line-9'));
      expect(gh, contains('### Crash Log'));

      expect(LoggingService.getLastCrashTime(), isNotNull);
      expect(LoggingService.getLastCrashSummary(), contains('crash-me'));
    });

    test('crash summary truncates over 100 chars', () async {
      await LoggingService.init(
        const LoggingConfig(
          appName: 'CrashSum',
          enableAggregation: false,
          startNewSession: false,
          enableConsole: false,
        ),
        store: MemoryLogFileStore(),
      );

      final long = 'x' * 150;
      LoggingService.severe(long);
      await LoggingService.flush();

      final summary = LoggingService.getLastCrashSummary();
      expect(summary, isNotNull);
      expect(summary!.endsWith('...'), isTrue);
      expect(summary.length, lessThanOrEqualTo(104));
    });

    test('memory exportLogs / exportLogsZip return null', () async {
      await LoggingService.init(
        const LoggingConfig(
          appName: 'MemExp',
          enableAggregation: false,
          startNewSession: false,
          enableConsole: false,
        ),
        store: MemoryLogFileStore(),
      );
      expect(await LoggingService.exportLogs(), isNull);
      expect(await LoggingService.exportLogsZip(), isNull);
    });

    test('file store sizes and getLogContent from disk', () async {
      final tempDir = await Directory.systemTemp.createTemp('siglat_exp_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final store = QueuedLogFileStore();
      await LoggingService.init(
        LoggingConfig(
          appName: 'FileExp',
          logDirectory: tempDir.path,
          enableAggregation: false,
          startNewSession: false,
          useIsolateWriter: false,
          enableConsole: false,
        ),
        store: store,
      );

      LoggingService.info('disk-line');
      LoggingService.severe('disk-crash');
      await LoggingService.flush();

      expect(await LoggingService.getLogFileSize(), greaterThan(0));
      expect(await LoggingService.getCrashLogFileSize(), greaterThan(0));

      final content = await LoggingService.getLogContent();
      expect(content, contains('disk-line'));
      expect(content, contains('=== CRASH LOG ==='));
    });
  });

  group('store export / search / rotate API', () {
    late Directory tempDir;
    late QueuedLogFileStore store;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('siglat_store_');
      store = QueuedLogFileStore();
      await LoggingService.init(
        LoggingConfig(
          appName: 'StoreP1',
          logDirectory: tempDir.path,
          enableAggregation: false,
          startNewSession: false,
          useIsolateWriter: false,
          enableConsole: false,
          maxLogFileSize: 300,
          maxLogFiles: 3,
        ),
        store: store,
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('search matchAll and maxLines', () async {
      LoggingService.info('alpha beta');
      LoggingService.info('alpha only');
      LoggingService.info('beta only');
      await LoggingService.flush();

      final orHits = await LoggingService.searchLogs(
        keywords: ['alpha', 'beta'],
      );
      expect(orHits.length, greaterThanOrEqualTo(2));

      final andHits = await LoggingService.searchLogs(
        keywords: ['alpha', 'beta'],
        matchAll: true,
      );
      expect(
        andHits.every((l) => l.contains('alpha') && l.contains('beta')),
        isTrue,
      );
      expect(andHits, isNotEmpty);

      final capped = await LoggingService.searchLogs(
        keywords: ['alpha'],
        maxLines: 1,
      );
      expect(capped, hasLength(1));
    });

    test('exportZip ExportType.today skips non-today rotated files', () async {
      LoggingService.info('today-main');
      await LoggingService.flush();

      final rotated = File(p.join(tempDir.path, 'StoreP1.log.1'));
      await rotated.writeAsString('old rotated\n');
      await rotated.setLastModified(
        DateTime.now().subtract(const Duration(days: 3)),
      );

      final exportDir = p.join(tempDir.path, 'exports');
      await Directory(exportDir).create();

      final todayZip = await store.exportZip(
        appName: 'StoreP1',
        exportDir: exportDir,
        type: ExportType.today,
      );
      expect(todayZip, isNotNull);
      expect(File(todayZip!).existsSync(), isTrue);

      final allZip = await store.exportZip(
        appName: 'StoreP1',
        exportDir: exportDir,
        type: ExportType.all,
      );
      expect(allZip, isNotNull);
      // all zip should be larger (includes rotated) when both exist
      expect(
        await File(allZip!).length(),
        greaterThan(await File(todayZip).length()),
      );
    });

    test('exportZip empty archive returns null', () async {
      await LoggingService.clearLogs();
      // Also remove crash if empty — clear() clears both buffers/files
      final exportDir = p.join(tempDir.path, 'empty_exports');
      await Directory(exportDir).create();

      // Delete physical files so archive has nothing to add
      final main = File(p.join(tempDir.path, 'StoreP1.log'));
      final crash = File(p.join(tempDir.path, 'StoreP1_crashes.log'));
      if (await main.exists()) await main.delete();
      if (await crash.exists()) await crash.delete();

      final zip = await store.exportZip(
        appName: 'StoreP1',
        exportDir: exportDir,
      );
      expect(zip, isNull);
    });

    test(
      'hard rotation creates .1 and rotateAndCleanupLogs succeeds',
      () async {
        for (var i = 0; i < 80; i++) {
          LoggingService.info('payload $i ${'y' * 40}');
        }
        await LoggingService.flush();

        final ok = await LoggingService.rotateAndCleanupLogs();
        expect(ok, isTrue);

        final rotated = File(p.join(tempDir.path, 'StoreP1.log.1'));
        expect(await rotated.exists(), isTrue);
        expect(await rotated.length(), greaterThan(0));
      },
    );

    test('maxLogFiles drops oldest rotated file', () async {
      // Force three rotations with small max size
      await LoggingService.dispose();
      store = QueuedLogFileStore();
      await LoggingService.init(
        LoggingConfig(
          appName: 'RotMax',
          logDirectory: tempDir.path,
          logFileName: 'tiny.log',
          maxLogFileSize: 120,
          maxLogFiles: 3,
          enableAggregation: false,
          startNewSession: false,
          useIsolateWriter: false,
          enableConsole: false,
        ),
        store: store,
      );

      Future<void> fillAndRotate() async {
        for (var i = 0; i < 30; i++) {
          LoggingService.info('r$i ${'z' * 30}');
        }
        await LoggingService.flush();
        await store.rotateIfNeeded();
        await LoggingService.flush();
      }

      await fillAndRotate();
      await fillAndRotate();
      await fillAndRotate();
      await fillAndRotate();

      expect(File(p.join(tempDir.path, 'tiny.log.1')).existsSync(), isTrue);
      // With maxLogFiles=3, index 3 must not remain
      expect(File(p.join(tempDir.path, 'tiny.log.3')).existsSync(), isFalse);
    });

    test('readTail truncates to maxBytes at newline', () async {
      await LoggingService.dispose();

      final reader = QueuedLogFileStore();
      await reader.open(
        logsDir: tempDir.path,
        logFileName: 'tail.log',
        crashLogFileName: 'tail_crashes.log',
        maxLogFileSize: 10 * 1024,
        maxLogFiles: 3,
        maxTotalLogSize: 50 * 1024,
        runStartupMaintenance: false,
      );

      final path = p.join(tempDir.path, 'tail.log');
      await File(path).writeAsString('HEADER\n${'body-line\n' * 200}');

      final tail = await reader.readTail(maxBytes: 80);
      expect(tail, isNot(contains('HEADER')));
      expect(tail, contains('body-line'));
      // Truncation keeps a tail window; may start mid-line then skip to next NL.
      expect(tail.length, lessThan(200));

      await reader.dispose();
    });
  });
}
