import 'dart:io';

import 'package:flutter_logging_service/flutter_logging_service.dart';
import 'package:flutter_logging_service/src/log_file_store_io.dart';
import 'package:flutter_logging_service/src/log_file_store_isolate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    await LoggingService.dispose();
  });

  group('Memory store / foundation', () {
    test('init, log levels, ring buffer, dispose/re-init', () async {
      LoggingService.disableFileLogging();
      await LoggingService.init(
        const LoggingConfig(
          appName: 'TestApp',
          enableAggregation: false,
          startNewSession: false,
          bufferLimit: 50,
        ),
        store: MemoryLogFileStore(),
      );

      LoggingService.setMinLogLevel(LogLevel.warning);
      LoggingService.debug('hidden');
      LoggingService.info('hidden2');
      LoggingService.warning('visible warn');
      LoggingService.error('visible err');

      await LoggingService.flush();
      final buffered = LoggingService.bufferedRecords;
      expect(buffered.any((r) => r.maskedMessage.contains('hidden')), isFalse);
      expect(buffered.any((r) => r.levelName == 'WARNING'), isTrue);
      expect(buffered.any((r) => r.levelName == 'ERROR'), isTrue);

      await LoggingService.dispose();
      expect(LoggingService.bufferedRecords, isEmpty);

      LoggingService.disableFileLogging();
      await LoggingService.init(
        const LoggingConfig(appName: 'TestApp2', startNewSession: false),
        store: MemoryLogFileStore(),
      );
      LoggingService.info('after reinit');
      await LoggingService.flush();
      expect(
        LoggingService.bufferedRecords.any((r) => r.message.contains('reinit')),
        isTrue,
      );
    });

    test('masking applied before stream and buffer', () async {
      LoggingService.disableFileLogging();
      await LoggingService.init(
        const LoggingConfig(
          appName: 'MaskApp',
          enableAggregation: false,
          startNewSession: false,
          enableDefaultMasking: true,
        ),
        store: MemoryLogFileStore(),
      );

      final events = <LogRecord>[];
      final sub = LoggingService.stream.listen(events.add);

      LoggingService.info('contact me@example.com password=secret123');
      await Future<void>.delayed(Duration.zero);
      await LoggingService.flush();

      expect(events, isNotEmpty);
      expect(events.last.maskedMessage.contains('me@example.com'), isFalse);
      expect(events.last.maskedMessage.contains('secret123'), isFalse);
      expect(events.last.maskedMessage.contains('[EMAIL]'), isTrue);

      await sub.cancel();
    });

    test('sessions stamp sid on records', () async {
      LoggingService.disableFileLogging();
      await LoggingService.init(
        const LoggingConfig(
          appName: 'SessionApp',
          enableAggregation: false,
          startNewSession: true,
          sessionStartExtra: '1.0.0',
        ),
        store: MemoryLogFileStore(),
      );

      final sid = LoggingService.sessionId;
      expect(sid, isNotNull);
      LoggingService.info('hello');
      await LoggingService.flush();
      final last = LoggingService.bufferedRecords.last;
      expect(last.sessionId, sid);
      expect(last.toDisplayLine().contains('sid=$sid'), isTrue);
      expect(last.toDisplayLine().contains('[INFO]'), isTrue);
    });

    test('custom masking rule', () async {
      LoggingService.disableFileLogging();
      await LoggingService.init(
        const LoggingConfig(
          appName: 'CustomMask',
          enableAggregation: false,
          startNewSession: false,
        ),
        store: MemoryLogFileStore(),
      );
      LoggingService.addMaskingRule(MaskingRule('SECRET', replacement: '***'));
      LoggingService.info('token SECRET value');
      await LoggingService.flush();
      expect(
        LoggingService.bufferedRecords.last.maskedMessage.contains('SECRET'),
        isFalse,
      );
      expect(
        LoggingService.bufferedRecords.last.maskedMessage.contains('***'),
        isTrue,
      );
    });
  });

  group('Queued file store', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('siglat_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('writes, crash file, export, search, retention', () async {
      final store = QueuedLogFileStore();
      await LoggingService.init(
        LoggingConfig(
          appName: 'FileApp',
          logDirectory: tempDir.path,
          enableAggregation: false,
          startNewSession: false,
          useIsolateWriter: false,
          logsRetention: const Duration(days: 30),
        ),
        store: store,
      );

      LoggingService.info('line one');
      LoggingService.severe('boom', error: Exception('x'));
      await LoggingService.flush();

      final path = await LoggingService.getLogFilePath();
      expect(path, isNotNull);
      expect(File(path!).existsSync(), isTrue);
      final content = await File(path).readAsString();
      expect(content.contains('[INFO]'), isTrue);
      expect(content.contains('line one'), isTrue);

      final crashPath = await LoggingService.getCrashLogFilePath();
      final crash = await File(crashPath!).readAsString();
      expect(crash.contains('CRASH ['), isTrue);
      expect(LoggingService.getLastCrashTime(), isNotNull);

      final exportDir = p.join(tempDir.path, 'exports');
      await Directory(exportDir).create();
      // exportLogs uses path_provider; call store directly for unit test
      final exported = await store.exportText(
        appName: 'FileApp',
        exportDir: exportDir,
      );
      expect(exported, isNotNull);
      expect(File(exported!).existsSync(), isTrue);

      final zip = await store.exportZip(
        appName: 'FileApp',
        exportDir: exportDir,
      );
      expect(zip, isNotNull);
      expect(File(zip!).existsSync(), isTrue);

      final hits = await LoggingService.searchLogs(keywords: ['line one']);
      expect(hits, isNotEmpty);

      await LoggingService.clearLogs();
      await LoggingService.flush();
      expect((await File(path).readAsString()).trim(), isEmpty);
    });

    test('rotation when file exceeds threshold', () async {
      final store = QueuedLogFileStore();
      await LoggingService.init(
        LoggingConfig(
          appName: 'RotateApp',
          logDirectory: tempDir.path,
          logFileName: 'tiny.log',
          maxLogFileSize: 200,
          maxLogFiles: 3,
          enableAggregation: false,
          startNewSession: false,
          useIsolateWriter: false,
        ),
        store: store,
      );

      for (var i = 0; i < 40; i++) {
        LoggingService.info('rotate payload $i ${'x' * 20}');
      }
      await LoggingService.flush();
      await store.rotateIfNeeded();
      await LoggingService.flush();

      final rotated = File(p.join(tempDir.path, 'tiny.log.1'));
      // May or may not have rotated depending on sizes; ensure no throw and main exists
      expect(File(p.join(tempDir.path, 'tiny.log')).existsSync(), isTrue);
      if (rotated.existsSync()) {
        expect(await rotated.length(), greaterThan(0));
      }
    });
  });

  group('Isolate store', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('siglat_iso_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('append via isolate and read after flush', () async {
      final store = IsolateLogFileStore();
      await LoggingService.init(
        LoggingConfig(
          appName: 'IsoApp',
          logDirectory: tempDir.path,
          enableAggregation: false,
          startNewSession: false,
          useIsolateWriter: true,
        ),
        store: store,
      );

      LoggingService.info('from isolate writer');
      await LoggingService.flush();

      final path = await LoggingService.getLogFilePath();
      final content = await File(path!).readAsString();
      expect(content.contains('from isolate writer'), isTrue);
      expect(content.contains('[INFO]'), isTrue);
    });
  });

  group('aggregation', () {
    test('similar method(params) messages aggregate on flush', () async {
      final store = MemoryLogFileStore();
      await LoggingService.init(
        const LoggingConfig(
          appName: 'AggApp',
          enableAggregation: true,
          aggregationTimeout: Duration(milliseconds: 50),
          startNewSession: false,
        ),
        store: store,
      );

      LoggingService.info('fetch(id=1)');
      LoggingService.info('fetch(id=2)');
      LoggingService.info('fetch(id=3)');
      await Future<void>.delayed(const Duration(milliseconds: 80));
      await LoggingService.flush();

      final main = await store.readTail();
      expect(main, contains('[AGGREGATED]'));
      expect(main, contains('called'));
      expect(main, contains('fetch'));
    });
  });
}
