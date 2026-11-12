import 'package:flutter/foundation.dart';

import 'logging_service.dart';

/// Helper class for logging in static contexts.
///
/// Automatically detects the calling component name from the stack trace
/// (matching Service, Dao, and Repository class patterns).
///
/// **Performance note:** Stack trace parsing is skipped entirely in release
/// mode to avoid the overhead of [StackTrace.current] and regex matching.
/// Use the [Loggable] mixin instead when you need component names in release
/// builds, as it derives the name from [runtimeType] which is much cheaper.
class Log {
  // Pre-compiled regexes to avoid re-compiling on every call.
  static final RegExp _servicePattern = RegExp(r'(\w+Service)\.(\w+)');
  static final RegExp _daoPattern = RegExp(r'(\w+Dao)\.(\w+)');
  static final RegExp _repoPattern = RegExp(r'(\w+Repository)\.(\w+)');

  /// Get component name from stack trace.
  ///
  /// Returns `null` in release mode to avoid expensive stack trace parsing.
  static String? _getComponentFromStackTrace() {
    // Skip expensive stack trace parsing in release mode
    if (kReleaseMode) return null;

    try {
      final stackTrace = StackTrace.current;
      final lines = stackTrace.toString().split('\n');

      // Look for the calling class in the stack trace
      // Format: #0  ClassName.methodName (file:line)
      for (final line in lines) {
        // Match patterns like "PreferencesService.getThemeMode"
        final match = _servicePattern.firstMatch(line);
        if (match != null) {
          return match.group(1);
        }

        // Match DAO patterns like "HabitDao.getAll"
        final daoMatch = _daoPattern.firstMatch(line);
        if (daoMatch != null) {
          return daoMatch.group(1);
        }

        // Match repository patterns like "HabitRepository.fetch"
        final repoMatch = _repoPattern.firstMatch(line);
        if (repoMatch != null) {
          return repoMatch.group(1);
        }
      }
    } catch (e) {
      // Fallback if stack trace parsing fails
    }
    return null;
  }

  /// Log a debug message.
  ///
  /// Only logged in debug mode (release builds skip this entirely).
  static void debug(String message, {Object? error, StackTrace? stackTrace}) {
    LoggingService.debug(
      message,
      component: _getComponentFromStackTrace(),
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Log an info message.
  static void info(String message, {Object? error, StackTrace? stackTrace}) {
    LoggingService.info(
      message,
      component: _getComponentFromStackTrace(),
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Log a warning message.
  static void warning(String message, {Object? error, StackTrace? stackTrace}) {
    LoggingService.warning(
      message,
      component: _getComponentFromStackTrace(),
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Log an error message.
  static void error(String message, {Object? error, StackTrace? stackTrace}) {
    LoggingService.error(
      message,
      component: _getComponentFromStackTrace(),
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Log a severe error (crash-level).
  static void severe(String message, {Object? error, StackTrace? stackTrace}) {
    LoggingService.severe(
      message,
      component: _getComponentFromStackTrace(),
      error: error,
      stackTrace: stackTrace,
    );
  }
}
