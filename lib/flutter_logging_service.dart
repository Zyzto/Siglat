/// A comprehensive logging service for Flutter apps.
///
/// Provides file-based persistent logging with automatic rotation,
/// log aggregation, crash tracking, sessions, masking, streaming,
/// zip export, and an optional in-app [LogViewer]:
///
/// - [LoggingService] — core service with file persistence
/// - [Log] — static helper with automatic component detection
/// - [Loggable] — mixin for class-level logging
/// - [LoggingConfig] — configuration options
/// - [LogLevel] / [ExportType] — level constants and export filters
/// - [LogRecord] — structured log events
/// - [MaskingRule] — PII / secret redaction
/// - [LogViewer] — reusable in-app log viewer widget
library;

export 'src/logging_service.dart';
export 'src/log_helper.dart';
export 'src/loggable_mixin.dart';
export 'src/logging_config.dart';
export 'src/logging_levels.dart';
export 'src/log_record.dart';
export 'src/log_masking.dart';
export 'src/log_file_store.dart';
export 'src/widgets/log_viewer.dart';
