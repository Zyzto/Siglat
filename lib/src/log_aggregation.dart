import 'dart:async';

import 'log_record.dart';

/// Internal buffered entry for aggregation.
class AggregationEntry {
  final LogRecord record;
  bool consoleLogged;

  AggregationEntry(this.record, {this.consoleLogged = false});
}

/// A group of similar messages ready to flush as one line.
class AggregatedGroup {
  final String levelName;
  final String? component;
  final String baseMessage;
  final List<String> variableParts;
  final int count;
  final DateTime firstTimestamp;
  final DateTime lastTimestamp;
  final String? sessionId;

  AggregatedGroup({
    required this.levelName,
    this.component,
    required this.baseMessage,
    required this.variableParts,
    required this.count,
    required this.firstTimestamp,
    required this.lastTimestamp,
    this.sessionId,
  });

  String formatSummary() {
    if (variableParts.isEmpty) return '';

    final paramMap = <String, List<String>>{};
    for (final part in variableParts) {
      for (final param in part.split(',')) {
        final trimmed = param.trim();
        final match = RegExp(r'(\w+)=(.+)').firstMatch(trimmed);
        if (match != null) {
          paramMap.putIfAbsent(match.group(1)!, () => []).add(match.group(2)!);
        }
      }
    }

    if (paramMap.isEmpty) {
      final uniqueParts = variableParts.toSet();
      if (uniqueParts.length <= 10) {
        return '(params: ${uniqueParts.join(", ")})';
      }
      return '(params: ${uniqueParts.take(5).join(", ")} ... and ${uniqueParts.length - 5} more)';
    }

    final summaries = <String>[];
    for (final entry in paramMap.entries) {
      final values = entry.value.toSet().toList();
      if (values.length == 1) {
        summaries.add('${entry.key}=${values.first}');
      } else if (values.length <= 5) {
        summaries.add('${entry.key}: ${values.join(", ")}');
      } else {
        summaries.add(
          '${entry.key}: ${values.take(3).join(", ")} ... and ${values.length - 3} more',
        );
      }
    }
    return summaries.isEmpty ? '' : '(${summaries.join(", ")})';
  }

  String toFileLine() {
    final componentStr = component != null ? '[$component] ' : '';
    final sid = sessionId != null ? ' sid=$sessionId' : '';
    final summary = formatSummary();
    return '[${firstTimestamp.toIso8601String()}] [$levelName] [AGGREGATED] '
        '$componentStr$baseMessage called $count times $summary$sid\n';
  }

  String toConsoleMessage() {
    final componentStr = component != null ? '[$component] ' : '';
    final summary = formatSummary();
    return '[AGGREGATED] $componentStr$baseMessage called $count times $summary';
  }
}

/// Result of attempting to buffer an entry for aggregation.
class AggregationAcceptResult {
  /// True when console output should be suppressed (similar message already seen).
  final bool suppressConsole;

  AggregationAcceptResult({required this.suppressConsole});
}

/// Buffers similar `method(params)` messages and flushes aggregates.
class LogAggregator {
  LogAggregator({
    this.timeout = const Duration(milliseconds: 100),
    this.maxBufferSize = 100,
    required this.onFlush,
  });

  final Duration timeout;
  final int maxBufferSize;
  final void Function(
    List<AggregationEntry> individuals,
    List<AggregatedGroup> groups,
  )
  onFlush;

  final List<AggregationEntry> _recent = [];
  Timer? _timer;

  bool get isEmpty => _recent.isEmpty;

  /// Returns whether console should be suppressed for this entry.
  /// The entry is always buffered for file-level aggregation.
  AggregationAcceptResult accept(AggregationEntry entry) {
    if (_recent.isEmpty) {
      _recent.add(entry);
      _schedule();
      return AggregationAcceptResult(suppressConsole: false);
    }

    final similar = _recent.where((log) {
      return log.record.component == entry.record.component &&
          log.record.levelName == entry.record.levelName &&
          _isSimilar(log.record.maskedMessage, entry.record.maskedMessage);
    }).toList();

    _recent.add(entry);
    if (_recent.length >= maxBufferSize) {
      flush();
      return AggregationAcceptResult(suppressConsole: similar.isNotEmpty);
    }

    _schedule();

    if (similar.isNotEmpty) {
      _tryAggregateGroup([...similar, entry]);
      return AggregationAcceptResult(suppressConsole: true);
    }
    return AggregationAcceptResult(suppressConsole: false);
  }

  void _tryAggregateGroup(List<AggregationEntry> similarLogs) {
    if (similarLogs.length < 2) return;
    final messages = similarLogs.map((l) => l.record.maskedMessage).toList();
    final base = _extractBase(messages);
    if (base == null &&
        similarLogs
                .map((m) => m.record.maskedMessage.split('(').first.trim())
                .toSet()
                .length !=
            1) {
      return;
    }
    final simpleBase =
        base ??
        '${similarLogs.first.record.maskedMessage.split('(').first.trim()}()';
    final group = AggregatedGroup(
      levelName: similarLogs.first.record.levelName,
      component: similarLogs.first.record.component,
      baseMessage: simpleBase,
      variableParts: similarLogs
          .map((log) => _variablePart(log.record.maskedMessage))
          .toList(),
      count: similarLogs.length,
      firstTimestamp: similarLogs.first.record.timestamp,
      lastTimestamp: similarLogs.last.record.timestamp,
      sessionId: similarLogs.first.record.sessionId,
    );
    // Remove from buffer — will be written via onFlush immediately
    _recent.removeWhere(similarLogs.contains);
    onFlush(const [], [group]);
  }

  void flush() {
    if (_recent.isEmpty) {
      _timer?.cancel();
      _timer = null;
      return;
    }

    final processed = <AggregationEntry>{};
    final individuals = <AggregationEntry>[];
    final groups = <AggregatedGroup>[];

    for (final entry in List<AggregationEntry>.from(_recent)) {
      if (processed.contains(entry)) continue;

      final similar = _recent
          .where(
            (log) =>
                !processed.contains(log) &&
                log.record.component == entry.record.component &&
                log.record.levelName == entry.record.levelName &&
                _isSimilar(
                  log.record.maskedMessage,
                  entry.record.maskedMessage,
                ),
          )
          .toList();

      if (similar.length >= 2) {
        final messages = similar.map((l) => l.record.maskedMessage).toList();
        final base = _extractBase(messages);
        final simpleBase =
            base ??
            '${similar.first.record.maskedMessage.split('(').first.trim()}()';
        if (base != null ||
            similar
                    .map((m) => m.record.maskedMessage.split('(').first.trim())
                    .toSet()
                    .length ==
                1) {
          groups.add(
            AggregatedGroup(
              levelName: entry.record.levelName,
              component: entry.record.component,
              baseMessage: simpleBase,
              variableParts: similar
                  .map((log) => _variablePart(log.record.maskedMessage))
                  .toList(),
              count: similar.length,
              firstTimestamp: similar.first.record.timestamp,
              lastTimestamp: similar.last.record.timestamp,
              sessionId: entry.record.sessionId,
            ),
          );
          processed.addAll(similar);
          continue;
        }
      }
      individuals.add(entry);
      processed.add(entry);
    }

    _recent.clear();
    _timer?.cancel();
    _timer = null;
    onFlush(individuals, groups);
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    _recent.clear();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(timeout, flush);
  }

  static bool _isSimilar(String msg1, String msg2) {
    final method1 = msg1.split('(').first.trim();
    final method2 = msg2.split('(').first.trim();
    if (method1 != method2) return false;
    if (!msg1.contains('(') || !msg2.contains('(')) return false;
    return true;
  }

  static String? _extractBase(List<String> messages) {
    if (messages.isEmpty) return null;
    final methodName = messages.first.split('(').first.trim();
    final patterns = messages.map((msg) {
      return RegExp(r'\(([^)]+)\)').firstMatch(msg)?.group(1) ?? '';
    }).toList();
    if (patterns.every((p) => p.isNotEmpty)) {
      final counts = <String, int>{};
      for (final p in patterns) {
        counts[p] = (counts[p] ?? 0) + 1;
      }
      if (counts.values.every((c) => c == 1)) {
        return '$methodName()';
      }
    }
    return null;
  }

  static String _variablePart(String message) {
    return RegExp(r'\(([^)]+)\)').firstMatch(message)?.group(1) ?? '';
  }
}
