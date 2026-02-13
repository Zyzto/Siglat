/// A comprehensive logging service for Flutter apps.
///
/// Provides file-based persistent logging with automatic rotation,
/// log aggregation, crash tracking, and multiple logging APIs:
///
/// - [LoggingService] — core service with file persistence
/// - [Log] — static helper with automatic component detection
/// - [Loggable] — mixin for class-level logging
/// - [LoggingConfig] — configuration options
/// - [LogLevel] — log level constants
library;

export 'src/logging_service.dart';
export 'src/log_helper.dart';
export 'src/loggable_mixin.dart';
export 'src/logging_config.dart';
export 'src/logging_levels.dart';
