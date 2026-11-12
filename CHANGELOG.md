# Changelog

All notable changes to this project will be documented in this file.

## [1.0.0] - 2026-11-12

### Breaking changes

- Migrate widgets and public UI types to `package:material_ui`. Consumers must
  migrate their Material imports and theme types together with this upgrade.
- Require Flutter 3.50.0 / Dart 3.14.0. Update CI, examples, widget tests, and
  localization delegates for the standalone UI packages.

## [0.2.3] - 2026-08-22

### Changed
- Develop and CI on Flutter 3.47.1 / Dart 3.13.1 via FVM
- Upgrade `archive` to 4.1.0 and `path_provider` to 2.1.6

## [0.2.2] - 2026-08-22

### Fixed
- Await export helpers so `dart analyze` is clean for pub.dev publish

## [0.2.1] - 2026-08-22

### Added
- `LogViewerLabels.debugPlus` / `infoPlus` / `warningPlus` / `errorPlus` so hosts can localize level filters
- `GitHubLogLabels` for `formatLogsForGitHub` issue headings
- Five-locale example catalog (en / ar / ja / zh / es) with a flag language menu, circular theme reveal, and layout toggle

### Changed
- `LogViewer` keeps log lines LTR so ISO timestamps stay stable in RTL
- GitHub Pages deploys from CI after tests pass on `main`

## [0.2.0] - 2026-08-06

### Added
- **LogFileStore** abstraction with queued IO, memory/stub (web), and isolate-backed writers
- **Sessions** via `startSession()` / `sessionStartExtra` (file lines keep `[LEVEL]` markers; `sid=` suffix)
- **Masking** with `MaskingRule`, `addMaskingRule(s)`, and opt-in `enableDefaultMasking`
- **Real-time stream**: `LoggingService.stream` of `LogRecord` (post-mask, pre-aggregation)
- **In-memory ring buffer** (`bufferLimit`, default 2000) for web / live viewer fallback
- **Zip export** (`exportLogsZip`), **searchLogs**, and reusable **LogViewer** widget
- **Retention**: `logsRetention` config + `clearLogsBefore(Duration)`
- **Lifecycle**: `flush()`, `dispose()`, `setMinLogLevel()`, re-`init` after dispose
- **Backpressure**: `writeQueueCapacity` and optional per-level quotas (never drops error/severe)
- GitHub Actions CI (`dart analyze` + `flutter test`)
- Real unit tests (levels, ring buffer, masking, sessions, aggregation, export, dispose)

### Fixed
- Crash last-seen timestamp parsed from `CRASH [<iso>]` instead of `DateTime.now()`
- Unconditional `dart:io` removed from the public orchestration path (web-safe stub store)
- Partial init failure cleans up before console/memory fallback

### Changed
- Relabeled previously shipped aggregation work as **0.1.1** (matches git tag `v0.1.1`)
- Console printing is now **internal** (ANSI `[appName] [LEVEL] …`); no `easy_logger` dependency
- Console muted in **release** by default (`enableConsoleInRelease`); profile stays on
- `SEVERE` still writes `[SEVERE]` to files but prints as `[ERROR]` on console (easy_logger parity)

### Removed
- Dependency on `easy_logger`

## [0.1.1] - 2026-02-13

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
- Updated README with performance notes and aggregation behavior.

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
