import 'package:flutter_logging_service/flutter_logging_service.dart';
import 'package:flutter_logging_service/src/log_ring_buffer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LogLevel', () {
    test('fromName aliases and unknown default', () {
      expect(LogLevel.fromName('DEBUG'), LogLevel.debug);
      expect(LogLevel.fromName('WARN'), LogLevel.warning);
      expect(LogLevel.fromName('warning'), LogLevel.warning);
      expect(LogLevel.fromName('SEVERE'), LogLevel.severe);
      expect(LogLevel.fromName('nope'), LogLevel.info);
    });

    test('toName round-trip defaults', () {
      expect(LogLevel.toName(LogLevel.debug), 'DEBUG');
      expect(LogLevel.toName(LogLevel.error), 'ERROR');
      expect(LogLevel.toName(99), 'INFO');
    });
  });

  group('LoggingConfig', () {
    test('defaults file names from appName', () {
      const c = LoggingConfig(appName: 'MyApp');
      expect(c.logFileName, 'MyApp.log');
      expect(c.crashLogFileName, 'MyApp_crashes.log');
    });

    test('resolveMinLogLevel uses releaseMode when unset', () {
      const c = LoggingConfig(appName: 'X');
      expect(c.resolveMinLogLevel(releaseMode: false), LogLevel.debug);
      expect(c.resolveMinLogLevel(releaseMode: true), LogLevel.info);

      const pinned = LoggingConfig(appName: 'X', minLogLevel: LogLevel.warning);
      expect(pinned.resolveMinLogLevel(releaseMode: true), LogLevel.warning);
    });
  });

  group('LogRecord', () {
    test('toFileLine includes component, error, stack, sid', () {
      final r = LogRecord(
        timestamp: DateTime.utc(2024, 1, 2, 3, 4, 5),
        level: LogLevel.error,
        levelName: 'ERROR',
        message: 'raw',
        maskedMessage: 'masked',
        component: 'Api',
        error: 'boom',
        stackTrace: StackTrace.fromString('#0 fake'),
        sessionId: 'abc',
      );

      final file = r.toFileLine();
      expect(file, contains('[ERROR]'));
      expect(file, contains('[Api]'));
      expect(file, contains('masked'));
      expect(file, contains('sid=abc'));
      expect(file, contains('Error: boom'));
      expect(file, contains('StackTrace:'));
      expect(file, contains('#0 fake'));

      final display = r.toDisplayLine();
      expect(display, contains('sid=abc'));
      expect(display, isNot(contains('Error:')));
    });

    test('omits sid and component when null', () {
      final r = LogRecord(
        timestamp: DateTime.utc(2024, 1, 1),
        level: LogLevel.info,
        levelName: 'INFO',
        message: 'm',
        maskedMessage: 'm',
      );
      expect(r.toDisplayLine(), isNot(contains('sid=')));
      expect(r.toDisplayLine(), isNot(contains('[]')));
    });
  });

  group('LogRingBuffer', () {
    LogRecord rec(String msg) => LogRecord(
          timestamp: DateTime.now(),
          level: LogLevel.info,
          levelName: 'INFO',
          message: msg,
          maskedMessage: msg,
        );

    test('evicts oldest when over limit', () {
      final ring = LogRingBuffer(limit: 3);
      ring.add(rec('a'));
      ring.add(rec('b'));
      ring.add(rec('c'));
      ring.add(rec('d'));
      expect(ring.length, 3);
      expect(ring.records.map((r) => r.message).toList(), ['b', 'c', 'd']);
    });

    test('dump respects maxLines', () {
      final ring = LogRingBuffer(limit: 10);
      for (final m in ['a', 'b', 'c', 'd']) {
        ring.add(rec(m));
      }
      final dump = ring.dump(maxLines: 2);
      expect(dump, contains('c'));
      expect(dump, contains('d'));
      expect(dump, isNot(contains('] a')));
    });

    test('clear empties', () {
      final ring = LogRingBuffer(limit: 5)..add(rec('x'));
      ring.clear();
      expect(ring.length, 0);
      expect(ring.dump(), isEmpty);
    });
  });

  group('LoggingService ring bufferLimit', () {
    tearDown(() async {
      await LoggingService.dispose();
    });

    test('evicts oldest buffered records', () async {
      await LoggingService.init(
        const LoggingConfig(
          appName: 'Ring',
          enableAggregation: false,
          startNewSession: false,
          enableConsole: false,
          bufferLimit: 3,
        ),
        store: MemoryLogFileStore(),
      );

      // init already adds one record
      LoggingService.info('one');
      LoggingService.info('two');
      LoggingService.info('three');
      await LoggingService.flush();

      final msgs = LoggingService.bufferedRecords.map((r) => r.message).toList();
      expect(msgs.length, 3);
      expect(msgs, isNot(contains('LoggingService initialized')));
      expect(msgs.last, 'three');
    });
  });
}
