import 'dart:async';

import 'package:flutter_logging_service/flutter_logging_service.dart';
import 'package:flutter_logging_service/src/log_backpressure.dart';
import 'package:flutter_test/flutter_test.dart';

/// Completes [append] only after [release] so pending writes can stack up.
class GatedLogFileStore extends MemoryLogFileStore {
  final List<Completer<void>> _waiters = [];

  void release() {
    final waiters = List<Completer<void>>.from(_waiters);
    _waiters.clear();
    for (final c in waiters) {
      if (!c.isCompleted) c.complete();
    }
  }

  @override
  Future<void> append(String text) async {
    final c = Completer<void>();
    _waiters.add(c);
    await c.future;
    await super.append(text);
  }

  @override
  Future<void> flush() async {
    release();
    await super.flush();
  }
}

void main() {
  group('LogBackpressure', () {
    test('never drops error or severe', () {
      final bp = LogBackpressure(queueCapacity: 0);
      bp.enqueue();
      expect(bp.shouldDrop(LogLevel.error), isFalse);
      expect(bp.shouldDrop(LogLevel.severe), isFalse);
    });

    test('drops debug/info when pending >= capacity', () {
      final bp = LogBackpressure(queueCapacity: 2);
      bp.enqueue();
      bp.enqueue();
      expect(bp.pending, 2);
      expect(bp.shouldDrop(LogLevel.debug), isTrue);
      expect(bp.shouldDrop(LogLevel.info), isTrue);
      expect(bp.shouldDrop(LogLevel.warning), isFalse);
    });

    test('per-level quota drops after limit within window', () {
      final bp = LogBackpressure(
        queueCapacity: 1000,
        perLevelQuotas: {LogLevel.info: 2},
        quotaWindow: const Duration(seconds: 60),
      );
      expect(bp.shouldDrop(LogLevel.info), isFalse);
      expect(bp.shouldDrop(LogLevel.info), isFalse);
      expect(bp.shouldDrop(LogLevel.info), isTrue);
      expect(bp.shouldDrop(LogLevel.debug), isFalse);
    });

    test('reset clears pending and quota hits', () {
      final bp = LogBackpressure(
        queueCapacity: 1,
        perLevelQuotas: {LogLevel.info: 1},
      );
      bp.enqueue();
      expect(bp.shouldDrop(LogLevel.info), isTrue);
      bp.reset();
      expect(bp.pending, 0);
      expect(bp.shouldDrop(LogLevel.info), isFalse);
    });

    test('dequeue does not go below zero', () {
      final bp = LogBackpressure();
      bp.dequeue();
      expect(bp.pending, 0);
    });
  });

  group('LoggingService backpressure', () {
    tearDown(() async {
      await LoggingService.dispose();
    });

    test('drops info under write-queue pressure but keeps error', () async {
      final store = GatedLogFileStore();
      await LoggingService.init(
        const LoggingConfig(
          appName: 'BpApp',
          enableAggregation: false,
          startNewSession: false,
          writeQueueCapacity: 2,
        ),
        store: store,
      );

      // Drain init write(s).
      store.release();
      await LoggingService.flush();
      await LoggingService.clearLogs();
      store.release();
      await Future<void>.delayed(Duration.zero);

      LoggingService.info('keep-1');
      LoggingService.info('keep-2');
      // pending >= 2 → further info dropped
      LoggingService.info('dropped-info');
      LoggingService.error('keep-error');

      store.release();
      await LoggingService.flush();

      final buffered = LoggingService.bufferedRecords;
      expect(buffered.any((r) => r.message.contains('dropped-info')), isFalse);
      expect(buffered.any((r) => r.message.contains('keep-error')), isTrue);
      expect(buffered.any((r) => r.message.contains('keep-1')), isTrue);
    });
  });
}
