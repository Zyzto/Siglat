import 'dart:io';

import 'package:flutter_logging_service/flutter_logging_service.dart';
import 'package:flutter_logging_service/src/log_file_store_factory_io.dart'
    as io;
import 'package:flutter_logging_service/src/log_file_store_io.dart';
import 'package:flutter_logging_service/src/log_file_store_isolate.dart';
import 'package:flutter_logging_service/src/log_file_store_stub.dart' as stub;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('platform factory', () {
    test('IO factory selects isolate vs queued store', () {
      expect(
        io.createPlatformLogFileStore(useIsolate: true),
        isA<IsolateLogFileStore>(),
      );
      expect(
        io.createPlatformLogFileStore(useIsolate: false),
        isA<QueuedLogFileStore>(),
      );
    });

    test('web stub factory always returns MemoryLogFileStore', () {
      expect(
        stub.createPlatformLogFileStore(useIsolate: true),
        isA<MemoryLogFileStore>(),
      );
      expect(
        stub.createPlatformLogFileStore(useIsolate: false),
        isA<MemoryLogFileStore>(),
      );
    });
  });

  group('maxTotalLogSize cleanup', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('siglat_total_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('startup cleanup deletes oldest files until under budget', () async {
      final main = File(p.join(tempDir.path, 'cap.log'));
      final r1 = File(p.join(tempDir.path, 'cap.log.1'));
      final r2 = File(p.join(tempDir.path, 'cap.log.2'));
      await main.writeAsString('m' * 80);
      await r1.writeAsString('1' * 80);
      await r2.writeAsString('2' * 80);

      final old = DateTime.now().subtract(const Duration(days: 2));
      final older = DateTime.now().subtract(const Duration(days: 5));
      await r2.setLastModified(older);
      await r1.setLastModified(old);
      await main.setLastModified(DateTime.now());

      final store = QueuedLogFileStore();
      await store.open(
        logsDir: tempDir.path,
        logFileName: 'cap.log',
        crashLogFileName: 'cap_crashes.log',
        maxLogFileSize: 10 * 1024,
        maxLogFiles: 5,
        maxTotalLogSize: 120, // 240 bytes of logs → must delete
        runStartupMaintenance: true,
      );

      final remaining = <String>[
        if (await main.exists()) 'main',
        if (await r1.exists()) 'r1',
        if (await r2.exists()) 'r2',
      ];
      var total = 0;
      for (final f in [main, r1, r2]) {
        if (await f.exists()) total += await f.length();
      }
      expect(total, lessThanOrEqualTo(120));
      // Oldest (r2) should be gone first
      expect(remaining, isNot(contains('r2')));

      await store.dispose();
    });
  });
}
