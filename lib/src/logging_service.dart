import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'console_logger.dart';
import 'log_aggregation.dart';
import 'log_backpressure.dart';
import 'log_file_store.dart';
import 'log_masking.dart';
import 'log_record.dart';
import 'log_ring_buffer.dart';
import 'log_session.dart';
import 'logging_config.dart';
import 'logging_levels.dart';

/// Optional copy for [LoggingService.formatLogsForGitHub] headings.
class GitHubLogLabels {
  const GitHubLogLabels({
    this.notInitialized = '_LoggingService not initialized_',
    this.webLogs = '### Logs (web / memory)',
    this.empty = '(empty)',
    this.mainLog = '### Main Log (last {count} lines)',
    this.crashLog = '### Crash Log',
  });

  final String notInitialized;
  final String webLogs;
  final String empty;
  final String mainLog;
  final String crashLog;

  String formatMainLog(int count) =>
      mainLog.replaceAll('{count}', '$count');
}

/// Core logging service with file persistence, aggregation, sessions,
/// masking, streaming, and optional isolate-backed writes.
class LoggingService {
  static ConsoleLogger? _console;
  static LoggingConfig? _config;
  static bool _initialized = false;
  static bool _disableFileLogging = false;

  static LogFileStore? _store;
  static LogAggregator? _aggregator;
  static bool _aggregationEnabled = true;

  static int _minLogLevel = 0;
  static DateTime? _lastCrashTime;
  static String? _lastCrashSummary;

  static final LogSession _session = LogSession();
  static final LogMasker _masker = LogMasker();
  static LogRingBuffer _ring = LogRingBuffer();
  static LogBackpressure _backpressure = LogBackpressure();

  static final StreamController<LogRecord> _streamController =
      StreamController<LogRecord>.broadcast();

  /// Real-time log stream (post-mask, pre-file-aggregation).
  static Stream<LogRecord> get stream => _streamController.stream;

  /// Current session id, if any.
  static String? get sessionId => _session.id;

  /// In-memory ring buffer snapshot.
  static List<LogRecord> get bufferedRecords => _ring.records;

  /// Disable file logging (useful for tests). Forces [MemoryLogFileStore].
  static void disableFileLogging() {
    _disableFileLogging = true;
  }

  /// Initialize logging. Safe to call again after [dispose].
  ///
  /// [console] is for tests (inject output / release flags); omit in apps.
  static Future<void> init(
    LoggingConfig config, {
    LogFileStore? store,
    ConsoleLogger? console,
  }) async {
    if (_initialized) return;

    _config = config;
    _console = console ??
        ConsoleLogger(
          name: config.appName,
          enabled: config.enableConsole,
          enabledInRelease: config.enableConsoleInRelease,
        );
    _aggregationEnabled = config.enableAggregation;
    _minLogLevel = config.resolveMinLogLevel(releaseMode: kReleaseMode);
    _ring = LogRingBuffer(limit: config.bufferLimit);
    _backpressure = LogBackpressure(
      queueCapacity: config.writeQueueCapacity,
      perLevelQuotas: config.perLevelQuotas,
      quotaWindow: config.quotaWindow,
    );

    if (config.enableDefaultMasking) {
      _masker.addRules(LogMasker.defaultRules());
    }

    _aggregator = LogAggregator(
      timeout: config.aggregationTimeout,
      onFlush: _onAggregationFlush,
    );

    try {
      _store = store ??
          ((_disableFileLogging || kIsWeb)
              ? MemoryLogFileStore()
              : createPlatformLogFileStore(
                  useIsolate: config.useIsolateWriter,
                ));

      final logsDir = await _resolveLogsDir(config);
      await _store!.open(
        logsDir: logsDir,
        logFileName: config.logFileName,
        crashLogFileName: config.crashLogFileName,
        maxLogFileSize: config.maxLogFileSize,
        maxLogFiles: config.maxLogFiles,
        maxTotalLogSize: config.maxTotalLogSize,
      );

      if (config.logsRetention != null) {
        await _store!.clearLogsBefore(config.logsRetention!);
      }

      await _loadLastCrashInfo();

      _initialized = true;

      if (config.startNewSession) {
        startSession(extra: config.sessionStartExtra);
      } else {
        info('LoggingService initialized', component: 'LoggingService');
      }
    } catch (e) {
      _console?.error('[LoggingService] Failed to initialize: $e');
      await _resetPartialState();
      // Console-only fallback — rebuild aggregator after partial reset.
      _aggregator = LogAggregator(
        timeout: config.aggregationTimeout,
        onFlush: _onAggregationFlush,
      );
      _store = MemoryLogFileStore();
      await _store!.open(
        logsDir: 'fallback',
        logFileName: config.logFileName,
        crashLogFileName: config.crashLogFileName,
        maxLogFileSize: config.maxLogFileSize,
        maxLogFiles: config.maxLogFiles,
        maxTotalLogSize: config.maxTotalLogSize,
        runStartupMaintenance: false,
      );
      _initialized = true;
      info(
        'LoggingService initialized (console/memory fallback)',
        component: 'LoggingService',
      );
    }
  }

  static Future<String> _resolveLogsDir(LoggingConfig config) async {
    if (config.logDirectory != null) return config.logDirectory!;
    if (kIsWeb || _disableFileLogging || _store is MemoryLogFileStore) {
      return 'memory';
    }
    final directory = await getApplicationDocumentsDirectory();
    return p.join(directory.path, 'logs');
  }

  static Future<String> _resolveExportDir() async {
    if (kIsWeb || _disableFileLogging || _store is MemoryLogFileStore) {
      return 'memory-exports';
    }
    final directory = await getApplicationDocumentsDirectory();
    return p.join(directory.path, 'exports');
  }

  static Future<void> _resetPartialState() async {
    try {
      await _store?.dispose();
    } catch (_) {}
    _store = null;
    _aggregator?.dispose();
    _aggregator = null;
    _initialized = false;
  }

  /// Set minimum log level at runtime.
  static void setMinLogLevel(int level) {
    _minLogLevel = level;
  }

  /// Current minimum log level.
  static int get minLogLevel => _minLogLevel;

  /// Enable or disable log aggregation.
  static void setAggregationEnabled(bool enabled) {
    _aggregationEnabled = enabled;
    if (!enabled) {
      _aggregator?.flush();
    }
  }

  /// Start a new logging session.
  static String startSession({String? extra}) {
    final id = _session.start(extra: extra);
    final extraPart = extra != null && extra.isNotEmpty ? ' ($extra)' : '';
    info('Session started$extraPart', component: 'LoggingService');
    return id;
  }

  /// Add a masking rule (applied before console/file/stream).
  static void addMaskingRule(MaskingRule rule) => _masker.addRule(rule);

  /// Add multiple masking rules.
  static void addMaskingRules(Iterable<MaskingRule> rules) =>
      _masker.addRules(rules);

  /// Clear all masking rules.
  static void clearMaskingRules() => _masker.clear();

  static bool _shouldLog(int level) => level >= _minLogLevel;

  static void _emit(LogRecord record, {required bool allowAggregate}) {
    _ring.add(record);
    if (!_streamController.isClosed) {
      _streamController.add(record);
    }

    final hasError = record.error != null || record.stackTrace != null;
    final aggregator = _aggregator;
    if (_aggregationEnabled &&
        aggregator != null &&
        allowAggregate &&
        !hasError &&
        record.level <= LogLevel.warning) {
      final entry = AggregationEntry(record);
      final result = aggregator.accept(entry);
      if (!result.suppressConsole) {
        entry.consoleLogged = true;
        _consoleWrite(record.levelName, _consoleText(record));
      }
      return;
    }

    _consoleWrite(record.levelName, _consoleText(record));
    if (record.error != null) {
      _consoleWrite(record.levelName, 'Error: ${record.error}');
    }
    _writeRecord(record);
  }

  static String _consoleText(LogRecord record) {
    final componentStr =
        record.component != null ? '[${record.component}] ' : '';
    return '$componentStr${record.maskedMessage}';
  }

  static void _consoleWrite(String levelName, String message) {
    final console = _console;
    if (console == null) return;
    switch (levelName) {
      case 'DEBUG':
        console.debug(message);
      case 'INFO':
        console.info(message);
      case 'WARNING':
        console.warning(message);
      case 'ERROR':
      case 'SEVERE':
        // easy_logger parity: SEVERE uses error styling and [ERROR] label
        console.error(message);
      default:
        console.info(message);
    }
  }

  static void _writeRecord(LogRecord record) {
    final store = _store;
    if (store == null || !_initialized) return;
    _backpressure.enqueue();
    store.append(record.toFileLine()).whenComplete(_backpressure.dequeue);
  }

  static void _onAggregationFlush(
    List<AggregationEntry> individuals,
    List<AggregatedGroup> groups,
  ) {
    for (final group in groups) {
      _consoleWrite(group.levelName, group.toConsoleMessage());
      final store = _store;
      if (store != null) {
        _backpressure.enqueue();
        store.append(group.toFileLine()).whenComplete(_backpressure.dequeue);
      }
    }
    for (final entry in individuals) {
      if (!entry.consoleLogged) {
        _consoleWrite(entry.record.levelName, _consoleText(entry.record));
      }
      _writeRecord(entry.record);
    }
  }

  static LogRecord _buildRecord({
    required int level,
    required String levelName,
    required String message,
    String? component,
    Object? error,
    StackTrace? stackTrace,
  }) {
    final maskedMessage = _masker.mask(message);
    final maskedError = error == null ? null : _masker.mask(error.toString());
    return LogRecord(
      timestamp: DateTime.now(),
      level: level,
      levelName: levelName,
      message: message,
      maskedMessage: maskedMessage,
      component: component,
      error: maskedError,
      stackTrace: stackTrace,
      sessionId: _session.id,
    );
  }

  static void _log({
    required int level,
    required String levelName,
    required String message,
    String? component,
    Object? error,
    StackTrace? stackTrace,
    bool allowAggregate = true,
    bool writeCrash = false,
  }) {
    if (!_shouldLog(level)) return;
    if (level == LogLevel.debug && kReleaseMode) return;
    if (_backpressure.shouldDrop(level)) return;

    final record = _buildRecord(
      level: level,
      levelName: levelName,
      message: message,
      component: component,
      error: error,
      stackTrace: stackTrace,
    );

    if (writeCrash) {
      _writeCrash(record);
      _lastCrashTime = record.timestamp;
      _lastCrashSummary = record.maskedMessage.length > 100
          ? '${record.maskedMessage.substring(0, 100)}...'
          : record.maskedMessage;
    }

    _emit(record, allowAggregate: allowAggregate);
  }

  static void _writeCrash(LogRecord record) {
    final store = _store;
    if (store == null) return;
    final buffer = StringBuffer()
      ..writeln('=' * 80)
      ..writeln('CRASH [${record.timestamp.toIso8601String()}]')
      ..writeln('Message: ${record.maskedMessage}');
    if (record.error != null) {
      buffer.writeln('Error: ${record.error}');
    }
    if (record.stackTrace != null) {
      buffer.writeln('StackTrace:');
      buffer.writeln(record.stackTrace);
    }
    if (record.sessionId != null) {
      buffer.writeln('Session: ${record.sessionId}');
    }
    buffer.writeln('=' * 80);
    buffer.writeln('');
    _backpressure.enqueue();
    store.appendCrash(buffer.toString()).whenComplete(_backpressure.dequeue);
  }

  static void debug(
    String message, {
    String? component,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      level: LogLevel.debug,
      levelName: 'DEBUG',
      message: message,
      component: component,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void info(
    String message, {
    String? component,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      level: LogLevel.info,
      levelName: 'INFO',
      message: message,
      component: component,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void warning(
    String message, {
    String? component,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      level: LogLevel.warning,
      levelName: 'WARNING',
      message: message,
      component: component,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void error(
    String message, {
    String? component,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      level: LogLevel.error,
      levelName: 'ERROR',
      message: message,
      component: component,
      error: error,
      stackTrace: stackTrace,
      allowAggregate: false,
    );
  }

  static void severe(
    String message, {
    String? component,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      level: LogLevel.severe,
      levelName: 'SEVERE',
      message: message,
      component: component,
      error: error,
      stackTrace: stackTrace,
      allowAggregate: false,
      writeCrash: true,
    );
  }

  static Future<void> _loadLastCrashInfo() async {
    try {
      final content = await _store?.readCrashFull();
      if (content == null || content.isEmpty) return;
      final lines = content.split('\n');
      final crashRe = RegExp(r'CRASH \[([^\]]+)\]');
      for (var i = lines.length - 1; i >= 0; i--) {
        final match = crashRe.firstMatch(lines[i]);
        if (match != null) {
          _lastCrashTime = DateTime.tryParse(match.group(1)!);
          final summaryLine = (i + 1 < lines.length) ? lines[i + 1] : lines[i];
          _lastCrashSummary = summaryLine.length > 100
              ? '${summaryLine.substring(0, 100)}...'
              : summaryLine;
          break;
        }
      }
    } catch (_) {}
  }

  /// Flush aggregation buffer and pending file writes.
  static Future<void> flush() async {
    _aggregator?.flush();
    await _store?.flush();
  }

  /// Dispose timers, drain queue, tear down store. Allows re-[init].
  static Future<void> dispose() async {
    try {
      _aggregator?.flush();
      await _store?.flush();
      await _store?.dispose();
    } catch (_) {}
    _aggregator?.dispose();
    _aggregator = null;
    _store = null;
    _config = null;
    _console = null;
    _initialized = false;
    _lastCrashTime = null;
    _lastCrashSummary = null;
    _session.clear();
    _masker.clear();
    _ring.clear();
    _backpressure.reset();
    _disableFileLogging = false;
  }

  static DateTime? getLastCrashTime() => _lastCrashTime;

  static String? getLastCrashSummary() => _lastCrashSummary;

  static Future<String?> getLogFilePath() async => _store?.getLogFilePath();

  static Future<String?> getCrashLogFilePath() async =>
      _store?.getCrashLogFilePath();

  static Future<int> getLogFileSize() async =>
      await _store?.getLogFileSize() ?? 0;

  static Future<int> getCrashLogFileSize() async =>
      await _store?.getCrashLogFileSize() ?? 0;

  /// Combined main + crash content (flushes first). Falls back to ring buffer.
  static Future<String> getLogContent({int maxLines = 1000}) async {
    if (!_initialized || _config == null) {
      throw StateError('LoggingService not initialized. Call init() first.');
    }
    await flush();

    final buffer = StringBuffer();
    final store = _store;

    if (kIsWeb || store is MemoryLogFileStore) {
      final dump = _ring.dump(maxLines: maxLines);
      buffer.writeln('=== MAIN LOG ===');
      if (dump.isEmpty) {
        buffer.writeln('(No log entries in memory buffer)');
        if (kIsWeb) {
          buffer.writeln(
            'Also check the browser console (DevTools → Console).',
          );
        }
      } else {
        buffer.writeln(dump);
      }
      buffer.writeln('');
      final crash = await store?.readCrashTail() ?? '';
      if (crash.trim().isNotEmpty) {
        buffer.writeln('=== CRASH LOG ===');
        buffer.writeln(crash);
      }
      return buffer.toString();
    }

    final main = await store!.readTail();
    final lines = main
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();
    buffer.writeln('=== MAIN LOG ===');
    if (lines.isEmpty) {
      buffer.writeln('(No log entries found)');
    } else {
      final start = lines.length > maxLines ? lines.length - maxLines : 0;
      if (start > 0) {
        buffer.writeln('... (showing last $maxLines lines) ...');
      }
      buffer.writeln(lines.sublist(start).join('\n'));
    }
    buffer.writeln('');

    final crash = await store.readCrashTail();
    if (crash.trim().isNotEmpty) {
      buffer.writeln('=== CRASH LOG ===');
      buffer.writeln(crash);
    }
    return buffer.toString();
  }

  static Future<String?> exportLogs() async {
    if (!_initialized || _config == null) return null;
    await flush();
    try {
      final exportDir = await _resolveExportDir();
      return await _store?.exportText(
        appName: _config!.appName,
        exportDir: exportDir,
      );
    } catch (e) {
      _console?.error('[LoggingService] exportLogs failed: $e');
      return null;
    }
  }

  /// Export logs as a zip archive. Call [flush] is done internally.
  static Future<String?> exportLogsZip({
    ExportType type = ExportType.all,
  }) async {
    if (!_initialized || _config == null) return null;
    await flush();
    try {
      final exportDir = await _resolveExportDir();
      return await _store?.exportZip(
        appName: _config!.appName,
        exportDir: exportDir,
        type: type,
      );
    } catch (e) {
      _console?.error('[LoggingService] exportLogsZip failed: $e');
      return null;
    }
  }

  /// Search on-disk (or memory) logs for keywords.
  static Future<List<String>> searchLogs({
    required List<String> keywords,
    bool matchAll = false,
    int maxLines = 2000,
  }) async {
    if (!_initialized) return const [];
    await flush();
    return await _store?.search(
          keywords: keywords,
          matchAll: matchAll,
          maxLines: maxLines,
        ) ??
        const [];
  }

  static Future<bool> rotateAndCleanupLogs() async {
    try {
      await _store?.rotateIfNeeded();
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> clearLogs() async {
    try {
      await flush();
      await _store?.clear();
      _ring.clear();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Delete rotated files older than [age].
  static Future<int> clearLogsBefore(Duration age) async {
    await flush();
    return await _store?.clearLogsBefore(age) ?? 0;
  }

  /// Format a GitHub issue body with recent (masked) logs.
  static Future<String> formatLogsForGitHub(
    String userDescription, {
    GitHubLogLabels labels = const GitHubLogLabels(),
  }) async {
    final buffer = StringBuffer()
      ..writeln(userDescription)
      ..writeln('')
      ..writeln('---')
      ..writeln('');

    if (!_initialized) {
      buffer.writeln(labels.notInitialized);
      return buffer.toString();
    }

    await flush();

    if (kIsWeb) {
      buffer.writeln(labels.webLogs);
      buffer.writeln('```');
      final dump = _ring.dump(maxLines: 500);
      buffer.writeln(dump.isEmpty ? labels.empty : dump);
      buffer.writeln('```');
      buffer.writeln('');
      return buffer.toString();
    }

    final content = await getLogContent(maxLines: 500);
    final lines = content.split('\n');
    buffer.writeln(labels.formatMainLog(lines.length));
    buffer.writeln('```');
    buffer.writeln(content);
    buffer.writeln('```');
    buffer.writeln('');

    final crash = await _store?.readCrashTail();
    if (crash != null && crash.trim().isNotEmpty) {
      buffer.writeln(labels.crashLog);
      buffer.writeln('```');
      buffer.writeln(crash);
      buffer.writeln('```');
    }
    return buffer.toString();
  }
}
