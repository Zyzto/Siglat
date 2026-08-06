import 'package:flutter/foundation.dart';

/// Internal ANSI console printer (replaces easy_logger).
///
/// Not exported from the package barrel. Format matches easy_logger 0.0.2:
/// `[name] [LEVEL] message` with level colors (warning = blue).
class ConsoleLogger {
  ConsoleLogger({
    required this.name,
    this.enabled = true,
    this.enabledInRelease = false,
    void Function(String line)? output,
    bool Function()? isReleaseMode,
  })  : _output = output ?? print,
        _isReleaseMode = isReleaseMode ?? (() => kReleaseMode);

  /// Prefix shown as `[name]` on each line (typically [LoggingConfig.appName]).
  final String name;

  /// Master switch for console output.
  final bool enabled;

  /// When false (default), console is muted in release builds.
  /// Profile mode stays enabled. Does not restore debug logs in release —
  /// [LoggingService] still hard-skips debug when `kReleaseMode`.
  final bool enabledInRelease;

  final void Function(String line) _output;
  final bool Function() _isReleaseMode;

  bool get isEnabled =>
      enabled && (!_isReleaseMode() || enabledInRelease);

  void debug(String message) => _write('DEBUG', message);

  void info(String message) => _write('INFO', message);

  void warning(String message) => _write('WARNING', message);

  void error(String message) => _write('ERROR', message);

  void _write(String level, String message) {
    if (!isEnabled) return;
    _output(_colorize(level, '[$name] [$level] $message'));
  }

  static String _colorize(String level, String text) {
    switch (level) {
      case 'DEBUG':
        return '\u001b[90m$text\u001b[0m'; // gray
      case 'INFO':
        return '\u001b[32m$text\u001b[0m'; // green
      case 'WARNING':
        return '\u001b[34m$text\u001b[0m'; // blue (easy_logger parity)
      case 'ERROR':
        return '\u001b[31m$text\u001b[0m'; // red
      default:
        return '\u001b[90m$text\u001b[0m';
    }
  }
}
