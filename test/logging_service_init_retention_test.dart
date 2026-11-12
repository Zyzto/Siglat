import 'dart:io';

import 'package:flutter_logging_service/flutter_logging_service.dart';
import 'package:flutter_logging_service/src/log_file_store_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class ThrowingOpenStore extends MemoryLogFileStore {
  @override
  Future<void> open({
    required String logsDir,
    required String logFileName,
    required String crashLogFileName,
    required int maxLogFileSize,
    required int maxLogFiles,
    required int maxTotalLogSize,
    bool runStartupMaintenance = true,
  }) async {
    throw StateError('open failed');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    await LoggingService.dispose();
  });

  group('init edges', () {
    test('open failure falls back to memory store', () async {
      await LoggingService.init(
        const LoggingConfig(
          appName: 'FailApp',
          enableAggregation: false,
          startNewSession: false,
          enableConsole: false,
        ),
        store: ThrowingOpenStore(),
      );

      LoggingService.info('still works');
      await LoggingService.flush();

      expect(
        LoggingService.bufferedRecords.any(
          (r) => r.message.contains('console/memory fallback'),
        ),
        isTrue,
      );
      expect(
        LoggingService.bufferedRecords.any((r) => r.message == 'still works'),
        isTrue,
      );
    });

    test('second init without dispose is a no-op', () async {
      await LoggingService.init(
        const LoggingConfig(
          appName: 'First',
          enableAggregation: false,
          startNewSession: false,
          enableConsole: false,
          minLogLevel: LogLevel.info,
        ),
        store: MemoryLogFileStore(),
      );

      LoggingService.debug('should-hide');
      await LoggingService.init(
        const LoggingConfig(
          appName: 'Second',
          enableAggregation: false,
          startNewSession: false,
          enableConsole: false,
          minLogLevel: LogLevel.debug,
        ),
        store: MemoryLogFileStore(),
      );

      LoggingService.debug('still-hidden');
      await LoggingService.flush();

      expect(
        LoggingService.bufferedRecords.any((r) => r.message.contains('hidden')),
        isFalse,
      );
      // App name on console is not re-applied; min level stays INFO.
      expect(LoggingService.minLogLevel, LogLevel.info);
    });
  });

  group('retention', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('siglat_ret_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('logsRetention deletes old rotated files on init', () async {
      final rotated = File(p.join(tempDir.path, 'RetApp.log.1'));
      await rotated.writeAsString('stale rotated content\n');
      await rotated.setLastModified(
        DateTime.now().subtract(const Duration(days: 10)),
      );
      expect(await rotated.exists(), isTrue);

      final store = QueuedLogFileStore();
      await LoggingService.init(
        LoggingConfig(
          appName: 'RetApp',
          logDirectory: tempDir.path,
          enableAggregation: false,
          startNewSession: false,
          useIsolateWriter: false,
          enableConsole: false,
          logsRetention: const Duration(days: 1),
        ),
        store: store,
      );

      expect(await rotated.exists(), isFalse);
    });

    test('clearLogsBefore returns deleted count', () async {
      final store = QueuedLogFileStore();
      await LoggingService.init(
        LoggingConfig(
          appName: 'RetApi',
          logDirectory: tempDir.path,
          enableAggregation: false,
          startNewSession: false,
          useIsolateWriter: false,
          enableConsole: false,
        ),
        store: store,
      );

      final rotated = File(p.join(tempDir.path, 'RetApi.log.1'));
      await rotated.writeAsString('old\n');
      await rotated.setLastModified(
        DateTime.now().subtract(const Duration(days: 5)),
      );

      final deleted = await LoggingService.clearLogsBefore(
        const Duration(days: 1),
      );
      expect(deleted, 1);
      expect(await rotated.exists(), isFalse);
    });
  });
}
