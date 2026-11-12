import 'dart:io';

import 'package:flutter_logging_service/flutter_logging_service.dart';
import 'package:flutter_logging_service/src/log_file_store_isolate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('siglat_iso_p2_');
  });

  tearDown(() async {
    await LoggingService.dispose();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<IsolateLogFileStore> openStore() async {
    final store = IsolateLogFileStore();
    await store.open(
      logsDir: tempDir.path,
      logFileName: 'iso.log',
      crashLogFileName: 'iso_crashes.log',
      maxLogFileSize: 5 * 1024 * 1024,
      maxLogFiles: 3,
      maxTotalLogSize: 50 * 1024 * 1024,
    );
    return store;
  }

  test('append, flush, search, exportZip, clear via isolate RPC', () async {
    final store = await openStore();

    await store.append('[ts] [INFO] hello isolate\n');
    await store.appendCrash('CRASH [2024-01-01T00:00:00.000] boom\n');
    await store.flush();

    final tail = await store.readTail();
    expect(tail, contains('hello isolate'));

    final hits = await store.search(keywords: ['hello']);
    expect(hits, isNotEmpty);

    final exportDir = p.join(tempDir.path, 'exports');
    await Directory(exportDir).create();
    final zip = await store.exportZip(appName: 'Iso', exportDir: exportDir);
    expect(zip, isNotNull);
    expect(File(zip!).existsSync(), isTrue);

    final text = await store.exportText(appName: 'Iso', exportDir: exportDir);
    expect(text, isNotNull);

    await store.clear();
    await store.flush();
    expect((await store.readTail()).trim(), isEmpty);

    await store.dispose();
  });

  test('clearLogsBefore via isolate deletes old rotated files', () async {
    final store = await openStore();
    final rotated = File(p.join(tempDir.path, 'iso.log.1'));
    await rotated.writeAsString('old\n');
    await rotated.setLastModified(
      DateTime.now().subtract(const Duration(days: 10)),
    );

    final deleted = await store.clearLogsBefore(const Duration(days: 1));
    expect(deleted, 1);
    expect(await rotated.exists(), isFalse);

    await store.dispose();
  });

  test('re-open replaces isolate and keeps writing', () async {
    final store = await openStore();
    await store.append('first\n');
    await store.flush();

    await store.open(
      logsDir: tempDir.path,
      logFileName: 'iso.log',
      crashLogFileName: 'iso_crashes.log',
      maxLogFileSize: 5 * 1024 * 1024,
      maxLogFiles: 3,
      maxTotalLogSize: 50 * 1024 * 1024,
    );

    await store.append('second\n');
    await store.flush();
    final tail = await store.readTail();
    expect(tail, contains('second'));

    await store.dispose();
  });

  test(
    'dispose mid-write does not hang; later ops fail or no-op safely',
    () async {
      final store = await openStore();

      // Fire appends without awaiting all, then dispose.
      final pending = <Future<void>>[
        store.append('a\n'),
        store.append('b\n'),
        store.append('c\n'),
      ];
      await store.dispose();

      for (final f in pending) {
        try {
          await f.timeout(const Duration(seconds: 2));
        } catch (_) {
          // disposed / cancelled is acceptable
        }
      }

      // Second dispose should be safe.
      await store.dispose();
    },
  );

  test('LoggingService with isolate writer end-to-end clear + size', () async {
    final store = IsolateLogFileStore();
    await LoggingService.init(
      LoggingConfig(
        appName: 'IsoSvc',
        logDirectory: tempDir.path,
        enableAggregation: false,
        startNewSession: false,
        useIsolateWriter: true,
        enableConsole: false,
      ),
      store: store,
    );

    LoggingService.info('svc-line');
    LoggingService.severe('svc-crash');
    await LoggingService.flush();

    expect(await LoggingService.getLogFileSize(), greaterThan(0));
    expect(await LoggingService.getCrashLogFileSize(), greaterThan(0));

    await LoggingService.clearLogs();
    await LoggingService.flush();
    expect(await LoggingService.getLogFileSize(), 0);
  });
}
