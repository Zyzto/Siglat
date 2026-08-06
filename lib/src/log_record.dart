import 'logging_levels.dart';

/// A single log event emitted by [LoggingService].
class LogRecord {
  /// When the log was created.
  final DateTime timestamp;

  /// Integer level ([LogLevel.debug] … [LogLevel.severe]).
  final int level;

  /// Level name (DEBUG, INFO, …).
  final String levelName;

  /// Original message before masking.
  final String message;

  /// Message after masking rules were applied.
  final String maskedMessage;

  /// Optional component / tag.
  final String? component;

  /// Optional error object (masked string form for display).
  final Object? error;

  /// Optional stack trace.
  final StackTrace? stackTrace;

  /// Current session id when the log was emitted.
  final String? sessionId;

  const LogRecord({
    required this.timestamp,
    required this.level,
    required this.levelName,
    required this.message,
    required this.maskedMessage,
    this.component,
    this.error,
    this.stackTrace,
    this.sessionId,
  });

  /// Format a Hisab-compatible file line:
  /// `[$timestamp] [$LEVEL] [component] message sid=<id>`
  String toFileLine() {
    final componentStr = component != null ? '[$component] ' : '';
    final sid = sessionId != null ? ' sid=$sessionId' : '';
    final buffer = StringBuffer();
    buffer.writeln(
      '[${timestamp.toIso8601String()}] [$levelName] $componentStr$maskedMessage$sid',
    );
    if (error != null) {
      buffer.writeln('Error: $error');
    }
    if (stackTrace != null) {
      buffer.writeln('StackTrace: $stackTrace');
    }
    return buffer.toString();
  }

  /// Compact single-line form for ring-buffer / web dumps.
  String toDisplayLine() {
    final componentStr = component != null ? '[$component] ' : '';
    final sid = sessionId != null ? ' sid=$sessionId' : '';
    return '[${timestamp.toIso8601String()}] [$levelName] $componentStr$maskedMessage$sid';
  }
}
