import 'package:flutter_logging_service/flutter_logging_service.dart';
import 'package:flutter_logging_service/src/log_aggregation.dart';
import 'package:flutter_test/flutter_test.dart';

LogRecord _rec(
  String message, {
  String levelName = 'INFO',
  int level = LogLevel.info,
  String? component,
  Object? error,
  StackTrace? stackTrace,
}) {
  return LogRecord(
    timestamp: DateTime.now(),
    level: level,
    levelName: levelName,
    message: message,
    maskedMessage: message,
    component: component,
    error: error,
    stackTrace: stackTrace,
  );
}

void main() {
  group('LogAggregator / AggregatedGroup', () {
    test('formatSummary lists key=value params', () {
      final group = AggregatedGroup(
        levelName: 'INFO',
        baseMessage: 'fetch()',
        variableParts: ['id=1', 'id=2', 'id=3'],
        count: 3,
        firstTimestamp: DateTime.now(),
        lastTimestamp: DateTime.now(),
      );
      final summary = group.formatSummary();
      expect(summary, contains('id:'));
      expect(summary, contains('1'));
      expect(summary, contains('2'));
      expect(group.toFileLine(), contains('[AGGREGATED]'));
      expect(group.toFileLine(), contains('called 3 times'));
    });

    test('formatSummary single value, truncation, and non-kv params', () {
      final single = AggregatedGroup(
        levelName: 'INFO',
        baseMessage: 'ping()',
        variableParts: ['id=1', 'id=1'],
        count: 2,
        firstTimestamp: DateTime.now(),
        lastTimestamp: DateTime.now(),
      );
      expect(single.formatSummary(), contains('id=1'));

      final many = AggregatedGroup(
        levelName: 'INFO',
        baseMessage: 'ping()',
        variableParts: [for (var i = 0; i < 8; i++) 'id=$i'],
        count: 8,
        firstTimestamp: DateTime.now(),
        lastTimestamp: DateTime.now(),
      );
      expect(many.formatSummary(), contains('... and'));

      final raw = AggregatedGroup(
        levelName: 'INFO',
        baseMessage: 'call()',
        variableParts: ['plain', 'other', 'plain'],
        count: 3,
        firstTimestamp: DateTime.now(),
        lastTimestamp: DateTime.now(),
      );
      expect(raw.formatSummary(), contains('params:'));
      expect(raw.formatSummary(), contains('plain'));

      final manyRaw = AggregatedGroup(
        levelName: 'INFO',
        baseMessage: 'call()',
        variableParts: [for (var i = 0; i < 12; i++) 'p$i'],
        count: 12,
        firstTimestamp: DateTime.now(),
        lastTimestamp: DateTime.now(),
      );
      expect(manyRaw.formatSummary(), contains('... and'));
    });

    test('toFileLine / toConsoleMessage include component and sid', () {
      final group = AggregatedGroup(
        levelName: 'INFO',
        component: 'Api',
        baseMessage: 'fetch()',
        variableParts: ['id=1'],
        count: 1,
        firstTimestamp: DateTime.utc(2024),
        lastTimestamp: DateTime.utc(2024),
        sessionId: 'sid1',
      );
      expect(group.toFileLine(), contains('[Api]'));
      expect(group.toFileLine(), contains('sid=sid1'));
      expect(group.toConsoleMessage(), contains('[Api]'));
      expect(group.toConsoleMessage(), startsWith('[AGGREGATED]'));
    });

    test('accept aggregates similar method(params) on flush', () async {
      List<AggregatedGroup>? groups;
      final agg = LogAggregator(
        timeout: const Duration(hours: 1),
        onFlush: (individuals, g) {
          groups = g;
        },
      );

      agg.accept(AggregationEntry(_rec('fetch(id=1)')));
      agg.accept(AggregationEntry(_rec('fetch(id=2)')));
      agg.flush();

      expect(groups, isNotNull);
      expect(groups!, hasLength(1));
      expect(groups!.first.count, 2);
      expect(groups!.first.baseMessage, 'fetch()');
    });

    test('different components do not merge', () {
      List<AggregatedGroup>? groups;
      List<AggregationEntry>? individuals;
      final agg = LogAggregator(
        timeout: const Duration(hours: 1),
        onFlush: (i, g) {
          individuals = i;
          groups = g;
        },
      );

      agg.accept(AggregationEntry(_rec('fetch(id=1)', component: 'A')));
      agg.accept(AggregationEntry(_rec('fetch(id=2)', component: 'B')));
      agg.flush();

      expect(groups, isEmpty);
      expect(individuals, hasLength(2));
    });

    test('maxBufferSize forces flush', () {
      var flushCount = 0;
      final agg = LogAggregator(
        timeout: const Duration(hours: 1),
        maxBufferSize: 3,
        onFlush: (_, _) => flushCount++,
      );

      agg.accept(AggregationEntry(_rec('a(1)')));
      agg.accept(AggregationEntry(_rec('b(1)')));
      expect(flushCount, 0);
      agg.accept(AggregationEntry(_rec('c(1)')));
      expect(flushCount, 1);
      expect(agg.isEmpty, isTrue);
    });
  });

  group('LoggingService aggregation', () {
    tearDown(() async {
      await LoggingService.dispose();
    });

    test(
      'writes [AGGREGATED] with count; ERROR/SEVERE stay individual',
      () async {
        final store = MemoryLogFileStore();
        await LoggingService.init(
          const LoggingConfig(
            appName: 'AggP0',
            enableAggregation: true,
            aggregationTimeout: Duration(milliseconds: 40),
            startNewSession: false,
            enableConsole: false,
          ),
          store: store,
        );

        LoggingService.info('fetch(id=1)');
        LoggingService.info('fetch(id=2)');
        LoggingService.error('fetch(id=9)');
        LoggingService.severe('fetch(id=10)');
        await Future<void>.delayed(const Duration(milliseconds: 80));
        await LoggingService.flush();

        final main = await store.readTail();
        expect(main, contains('[AGGREGATED]'));
        expect(main, contains('called 2 times'));
        expect(main, contains('fetch(id=9)'));
        expect(main, contains('fetch(id=10)'));
        // ERROR/SEVERE must not be folded into the aggregate count
        expect(main, isNot(contains('called 4 times')));
      },
    );

    test('messages with error/stackTrace skip aggregation', () async {
      final store = MemoryLogFileStore();
      await LoggingService.init(
        const LoggingConfig(
          appName: 'AggErr',
          enableAggregation: true,
          aggregationTimeout: Duration(milliseconds: 40),
          startNewSession: false,
          enableConsole: false,
        ),
        store: store,
      );

      LoggingService.info('fetch(id=1)', error: Exception('x'));
      LoggingService.info('fetch(id=2)', stackTrace: StackTrace.current);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      await LoggingService.flush();

      final main = await store.readTail();
      expect(main, isNot(contains('[AGGREGATED]')));
      expect(main, contains('fetch(id=1)'));
      expect(main, contains('fetch(id=2)'));
    });

    test('setAggregationEnabled(false) flushes pending individuals', () async {
      final store = MemoryLogFileStore();
      await LoggingService.init(
        const LoggingConfig(
          appName: 'AggOff',
          enableAggregation: true,
          aggregationTimeout: Duration(hours: 1),
          startNewSession: false,
          enableConsole: false,
        ),
        store: store,
      );

      LoggingService.info('pending(id=1)');
      // Still buffered in aggregator — not on disk yet as aggregate.
      LoggingService.setAggregationEnabled(false);
      await LoggingService.flush();

      final main = await store.readTail();
      expect(main, contains('pending(id=1)'));
    });

    test('different components do not aggregate together', () async {
      final store = MemoryLogFileStore();
      await LoggingService.init(
        const LoggingConfig(
          appName: 'AggComp',
          enableAggregation: true,
          aggregationTimeout: Duration(milliseconds: 40),
          startNewSession: false,
          enableConsole: false,
        ),
        store: store,
      );

      LoggingService.info('fetch(id=1)', component: 'Api');
      LoggingService.info('fetch(id=2)', component: 'Cache');
      await Future<void>.delayed(const Duration(milliseconds: 80));
      await LoggingService.flush();

      final main = await store.readTail();
      expect(main, isNot(contains('[AGGREGATED]')));
      expect(main, contains('fetch(id=1)'));
      expect(main, contains('fetch(id=2)'));
    });
  });
}
