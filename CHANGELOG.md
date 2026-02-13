# Changelog

All notable changes to this project will be documented in this file.

## [0.2.0] - 2026-02-13

### Improved
- **Aggregation no longer delays unique log messages**: Unique messages are
  now logged to console immediately; only repeated messages are buffered for
  aggregation. File-level aggregation still applies to all messages.
- **Stack trace parsing skipped in release mode**: The `Log` helper no longer
  calls `StackTrace.current` in release builds, reducing overhead.
- **Pre-compiled regex patterns** in `Log` helper for faster component detection.
- **Aggregation buffer capped at 100 entries** to prevent unbounded growth
  during heavy logging bursts.

### Removed
- Removed dead `sendLogsToGitHub()` method (always returned `false`).
  `formatLogsForGitHub()` is kept for bug-report formatting.

### Documentation
- Added library-level doc comment to the barrel export file.
- Updated README with performance notes, aggregation behavior, and API reference.

## [0.1.0+1] - 2025-01-15

### Added
- Initial release of flutter_logging_service package
- LoggingService with file persistence and log rotation
- LogHelper for convenient static logging with auto component detection
- LoggableMixin for automatic component detection in classes
- LoggingConfig for customizable configuration
- Support for log aggregation to reduce noise
- Separate crash log file for severe errors
- Cross-platform support (Android, iOS, Linux, macOS, Windows, Web)

### Features
- File-based logging with automatic rotation
- Configurable log file names and sizes
- Log level filtering (DEBUG, INFO, WARNING, ERROR, SEVERE)
- Automatic component name detection from stack traces
- Log export functionality
- Manual log rotation and cleanup
