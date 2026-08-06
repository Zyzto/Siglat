import 'logging_levels.dart';

/// Configuration for [LoggingService].
class LoggingConfig {
  /// Application name (console `[name]` prefix and export file names).
  final String appName;

  /// Main log file name (defaults to `$appName.log`).
  final String logFileName;

  /// Crash log file name (defaults to `${appName}_crashes.log`).
  final String crashLogFileName;

  /// Optional custom directory for logs (defaults to documents/logs).
  final String? logDirectory;

  /// Maximum size of a single log file in bytes (default: 5MB).
  final int maxLogFileSize;

  /// Maximum number of rotated log files to keep (default: 5).
  final int maxLogFiles;

  /// Maximum total size of all log files combined in bytes (default: 50MB).
  final int maxTotalLogSize;

  /// Enable log aggregation to reduce noise (default: true).
  final bool enableAggregation;

  /// Timeout for log aggregation (default: 100ms).
  final Duration aggregationTimeout;

  /// Minimum log level to accept. Null = DEBUG in debug mode, INFO in release.
  final int? minLogLevel;

  /// In-memory ring buffer capacity (default: 2000).
  final int bufferLimit;

  /// Optional string appended to the session-start log (e.g. app version).
  final String? sessionStartExtra;

  /// Auto-start a session on [LoggingService.init] (default: true).
  final bool startNewSession;

  /// Enable built-in PII/secret masking rules (default: false).
  final bool enableDefaultMasking;

  /// Delete rotated log files older than this duration on init (null = off).
  final Duration? logsRetention;

  /// Max pending write operations before backpressure drops low-level logs.
  final int writeQueueCapacity;

  /// Soft per-level quotas within [quotaWindow] (null = unlimited).
  final Map<int, int>? perLevelQuotas;

  /// Window for per-level quotas (default: 60s).
  final Duration quotaWindow;

  /// Use a dedicated IO isolate for file writes on IO platforms (default: true).
  final bool useIsolateWriter;

  /// Print ANSI-colored lines to the console (default: true).
  final bool enableConsole;

  /// Allow console output in release builds (default: false).
  ///
  /// Profile mode always allows console when [enableConsole] is true.
  /// Even when this is true, [LogLevel.debug] remains skipped in release
  /// (hard gate + default min level INFO).
  final bool enableConsoleInRelease;

  const LoggingConfig({
    required this.appName,
    String? logFileName,
    String? crashLogFileName,
    this.logDirectory,
    this.maxLogFileSize = 5 * 1024 * 1024,
    this.maxLogFiles = 5,
    this.maxTotalLogSize = 50 * 1024 * 1024,
    this.enableAggregation = true,
    this.aggregationTimeout = const Duration(milliseconds: 100),
    this.minLogLevel,
    this.bufferLimit = 2000,
    this.sessionStartExtra,
    this.startNewSession = true,
    this.enableDefaultMasking = false,
    this.logsRetention,
    this.writeQueueCapacity = 500,
    this.perLevelQuotas,
    this.quotaWindow = const Duration(seconds: 60),
    this.useIsolateWriter = true,
    this.enableConsole = true,
    this.enableConsoleInRelease = false,
  })  : logFileName = logFileName ?? '$appName.log',
        crashLogFileName = crashLogFileName ?? '${appName}_crashes.log';

  /// Effective min level when [minLogLevel] is null.
  int resolveMinLogLevel({required bool releaseMode}) {
    if (minLogLevel != null) return minLogLevel!;
    return releaseMode ? LogLevel.info : LogLevel.debug;
  }
}
