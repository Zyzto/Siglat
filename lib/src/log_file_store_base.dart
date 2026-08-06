import 'logging_levels.dart';

/// Platform-agnostic file persistence for logs.
///
/// Writes may be queued / offloaded; callers must [flush] before relying on
/// main-isolate reads of the same files.
abstract class LogFileStore {
  /// Initialize store with absolute [logsDir] (resolved on the main isolate).
  ///
  /// When [runStartupMaintenance] is false, skip rotate/cleanup on open
  /// (used by reader halves of isolate stores).
  Future<void> open({
    required String logsDir,
    required String logFileName,
    required String crashLogFileName,
    required int maxLogFileSize,
    required int maxLogFiles,
    required int maxTotalLogSize,
    bool runStartupMaintenance = true,
  });

  Future<void> append(String text);

  Future<void> appendCrash(String text);

  Future<void> rotateIfNeeded();

  Future<void> rotateOnStartup();

  Future<void> clear();

  /// Delete rotated files (and optionally main/crash) older than [age].
  Future<int> clearLogsBefore(Duration age);

  Future<String> readTail({int maxBytes = 5 * 1024 * 1024});

  Future<String> readCrashTail({int maxBytes = 1024 * 1024});

  Future<String?> readCrashFull();

  Future<String?> exportText({
    required String appName,
    required String exportDir,
  });

  Future<String?> exportZip({
    required String appName,
    required String exportDir,
    ExportType type = ExportType.all,
  });

  Future<List<String>> search({
    required List<String> keywords,
    bool matchAll = false,
    int maxLines = 2000,
  });

  Future<String?> getLogFilePath();

  Future<String?> getCrashLogFilePath();

  Future<int> getLogFileSize();

  Future<int> getCrashLogFileSize();

  /// Drain pending writes.
  Future<void> flush();

  Future<void> dispose();
}

/// In-memory store used for web, tests, and when file logging is disabled.
class MemoryLogFileStore implements LogFileStore {
  final StringBuffer _main = StringBuffer();
  final StringBuffer _crash = StringBuffer();
  String? _logsDir;
  String _logFileName = 'app.log';
  String _crashLogFileName = 'app_crashes.log';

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
    _logsDir = logsDir;
    _logFileName = logFileName;
    _crashLogFileName = crashLogFileName;
  }

  @override
  Future<void> append(String text) async => _main.write(text);

  @override
  Future<void> appendCrash(String text) async => _crash.write(text);

  @override
  Future<void> rotateIfNeeded() async {}

  @override
  Future<void> rotateOnStartup() async {}

  @override
  Future<void> clear() async {
    _main.clear();
    _crash.clear();
  }

  @override
  Future<int> clearLogsBefore(Duration age) async => 0;

  @override
  Future<String> readTail({int maxBytes = 5 * 1024 * 1024}) async {
    final s = _main.toString();
    if (s.length <= maxBytes) return s;
    return s.substring(s.length - maxBytes);
  }

  @override
  Future<String> readCrashTail({int maxBytes = 1024 * 1024}) async {
    final s = _crash.toString();
    if (s.length <= maxBytes) return s;
    return s.substring(s.length - maxBytes);
  }

  @override
  Future<String?> readCrashFull() async {
    final s = _crash.toString();
    return s.isEmpty ? null : s;
  }

  @override
  Future<String?> exportText({
    required String appName,
    required String exportDir,
  }) async {
    // Memory store cannot write export files; return null.
    return null;
  }

  @override
  Future<String?> exportZip({
    required String appName,
    required String exportDir,
    ExportType type = ExportType.all,
  }) async =>
      null;

  @override
  Future<List<String>> search({
    required List<String> keywords,
    bool matchAll = false,
    int maxLines = 2000,
  }) async {
    final lines = '${_main.toString()}\n${_crash.toString()}'.split('\n');
    final lower = keywords.map((k) => k.toLowerCase()).toList();
    final hits = <String>[];
    for (final line in lines) {
      if (line.trim().isEmpty) continue;
      final l = line.toLowerCase();
      final ok = matchAll
          ? lower.every(l.contains)
          : lower.any(l.contains);
      if (ok) hits.add(line);
      if (hits.length >= maxLines) break;
    }
    return hits;
  }

  @override
  Future<String?> getLogFilePath() async =>
      _logsDir == null ? null : '$_logsDir/$_logFileName';

  @override
  Future<String?> getCrashLogFilePath() async =>
      _logsDir == null ? null : '$_logsDir/$_crashLogFileName';

  @override
  Future<int> getLogFileSize() async => _main.length;

  @override
  Future<int> getCrashLogFileSize() async => _crash.length;

  @override
  Future<void> flush() async {}

  @override
  Future<void> dispose() async {
    _main.clear();
    _crash.clear();
  }
}
