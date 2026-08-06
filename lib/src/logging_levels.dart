/// Log level constants (higher value = more severe).
class LogLevel {
  static const int debug = 0;
  static const int info = 1;
  static const int warning = 2;
  static const int error = 3;
  static const int severe = 4;

  /// Convert a level name string to its integer constant.
  static int fromName(String name) {
    switch (name.toUpperCase()) {
      case 'DEBUG':
        return debug;
      case 'INFO':
        return info;
      case 'WARNING':
      case 'WARN':
        return warning;
      case 'ERROR':
        return error;
      case 'SEVERE':
        return severe;
      default:
        return info;
    }
  }

  /// Convert an integer level to its name.
  static String toName(int level) {
    switch (level) {
      case debug:
        return 'DEBUG';
      case info:
        return 'INFO';
      case warning:
        return 'WARNING';
      case error:
        return 'ERROR';
      case severe:
        return 'SEVERE';
      default:
        return 'INFO';
    }
  }
}

/// Export filter for zip / text exports.
enum ExportType {
  /// All available log files (main, crash, rotated).
  all,

  /// Only today's main + crash content (best-effort by file mtime / content).
  today,
}
