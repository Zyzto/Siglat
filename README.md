<!-- markdownlint-disable MD033 MD060 -->

<p align="center">
  <img src="assets/siglat-logo.svg" alt="Siglat" width="220" />
</p>

<h1 align="center">Siglat - سجلات</h1>

<p align="center">
  <strong>flutter_logging_service</strong><br/>
  Production-minded logging for Flutter — persistent files, crash capture,<br/>
  sessions, masking, live streaming, and an in-app viewer.
</p>

<p align="center">
  <a href="https://zyzto.github.io/Siglat/"><img alt="Live demo" src="https://img.shields.io/badge/live%20demo-zyzto.github.io%2FSiglat-8B6914?style=for-the-badge" /></a>
</p>

<p align="center">
  <a href="https://pub.dev/packages/flutter_logging_service"><img alt="pub.dev" src="https://img.shields.io/pub/v/flutter_logging_service.svg?style=flat-square&label=pub.dev&color=8B6914" /></a>
  <a href="https://github.com/Zyzto/Siglat"><img alt="repo" src="https://img.shields.io/badge/github-Zyzto%2FSiglat-C0C0C0?style=flat-square" /></a>
  <img alt="flutter" src="https://img.shields.io/badge/Flutter-%3E%3D3.0-C0C0C0?style=flat-square&logo=flutter&logoColor=white" />
  <a href="LICENSE"><img alt="license" src="https://img.shields.io/badge/license-MPL--2.0-8B6914?style=flat-square" /></a>
</p>

<p align="center">
  <strong><a href="https://zyzto.github.io/Siglat/">Live demo</a></strong>
  — open the example catalog in the browser<br/>
  <a href="https://zyzto.github.io/Siglat/">zyzto.github.io/Siglat</a>
</p>

<p align="center">
  <a href="https://zyzto.github.io/Siglat/">Live demo</a> ·
  <a href="#install">Install</a> ·
  <a href="#quick-start">Quick start</a> ·
  <a href="#screenshots">Screenshots</a> ·
  <a href="#features-at-a-glance">Features</a> ·
  <a href="#configuration">Config</a> ·
  <a href="#example">Example</a> ·
  <a href="CHANGELOG.md">Changelog</a> ·
  <a href="README.ar.md">العربية</a>
</p>

<p align="center">
  The name <strong>siglat</strong> comes from Arabic
  <span dir="rtl"><strong>سجلات</strong></span>
  (<em>sijillāt</em>): records / registers / logs —
  plural of <span dir="rtl"><em>سجل</em></span> (<em>sijill</em>).
</p>

---

## Why

Most Flutter apps start with `print` / `debugPrint`, then need:

- logs that survive process death
- a separate crash trail
- PII redaction before anything leaves the device
- a way to view / export / attach logs to a bug report

**Siglat** covers that path without pulling in a separate console package. Console output is built in (ANSI-colored); remote sinks are left to your app. File I/O runs off the UI isolate.

On pub.dev: [`flutter_logging_service`](https://pub.dev/packages/flutter_logging_service) · Repo: [Zyzto/Siglat](https://github.com/Zyzto/Siglat)

---

## Screenshots

<p align="center">
  <a href="https://zyzto.github.io/Siglat/">
    <img src="screenshots/viewer-en.png" alt="Log viewer (English) — live demo" width="180" />
    <img src="screenshots/viewer-ar.png" alt="Log viewer (Arabic) — live demo" width="180" />
    <img src="screenshots/filter-en.png" alt="Filter for error — live demo" width="180" />
  </a>
</p>

<p align="center">
  <sub>English viewer · Arabic RTL · Error filter — <a href="https://zyzto.github.io/Siglat/">try them in the live demo</a></sub>
</p>

<details>
<summary>Dark theme</summary>

<p align="center">
  <img src="screenshots/viewer-en-dark.png" alt="Log viewer, dark (English)" width="140" />
  <img src="screenshots/viewer-ar-dark.png" alt="Log viewer, dark (Arabic)" width="140" />
  <img src="screenshots/filter-ar.png" alt="Filter for error (Arabic)" width="140" />
</p>

<p align="center">
  <sub>English dark · Arabic dark · Arabic filter</sub>
</p>

</details>

Rendered from the [`example/`](example/) catalog (`flutter test test/screenshots_test.dart`).

---

## Features at a glance

| Area | What you get |
|------|----------------|
| **Files** | Rotating main log + dedicated crash file, size + age retention |
| **Console** | Internal ANSI printer; muted in release by default |
| **APIs** | `Log`, `Loggable` mixin, or `LoggingService` directly |
| **Sessions** | `sid=` on file lines without breaking `[LEVEL]` markers |
| **Privacy** | Opt-in default masks + custom `MaskingRule`s |
| **Live** | `LoggingService.stream`, ring buffer, `LogViewer` widget |
| **Export** | Text dump, zip, keyword search, GitHub issue body helper |
| **Perf** | Optional isolate writer, write queue, backpressure |

**Platforms:** Android, iOS, Linux, macOS, Windows (full). Web: console + memory buffer (no file isolate).

---

## Install

Version 1.0 requires Flutter 3.50 / Dart 3.14 and uses
`package:material_ui/material_ui.dart`. Migrate host Material imports and
public theme types together; legacy SDK Material types are not interchangeable.

```yaml
dependencies:
  flutter_logging_service: ^1.0.0
```

Or:

```bash
flutter pub add flutter_logging_service
```

```dart
import 'package:flutter_logging_service/flutter_logging_service.dart';
```

---

## Quick start

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await LoggingService.init(
    LoggingConfig(
      appName: 'MyApp',
      enableDefaultMasking: true,
      sessionStartExtra: '1.2.3',
    ),
  );

  runApp(const MyApp());
}
```

```dart
Log.info('User signed in');
Log.warning('Slow network', error: e, stackTrace: st);
Log.severe('Uncaught failure', error: e, stackTrace: st);

await LoggingService.exportLogsZip();
```

Initialize **before** other services that log.

---

## Ways to log

### `Log` — static helper

Auto-detects `*Service` / `*Dao` / `*Repository` from the stack in **debug/profile**. In **release**, stack parsing is skipped (no component); use `Loggable` if you need a name.

```dart
Log.debug('cache miss');
Log.info('synced 12 rows');
Log.error('upload failed', error: e, stackTrace: st);
```

### `Loggable` — mixin

Component name from `runtimeType` (cheap in release).

```dart
class ExpenseRepository with Loggable {
  Future<void> save() async {
    logInfo('saving expense');
    try {
      // …
    } catch (e, st) {
      logError('save failed', error: e, stackTrace: st);
    }
  }
}
```

### `LoggingService` — explicit component

```dart
LoggingService.info('route restored', component: 'Nav');
LoggingService.severe(
  'Flutter framework error',
  component: 'CrashHandler',
  error: details.exception,
  stackTrace: details.stack,
);
```

### Levels

| Level | Typical use | Notes |
|-------|-------------|--------|
| `DEBUG` | Dev noise | Skipped entirely in release |
| `INFO` | Normal events | Default min level in release |
| `WARNING` | Recoverable issues | |
| `ERROR` | Handled failures | Never aggregated |
| `SEVERE` | Crashes / fatal | Also written to the crash file |

---

## Configuration

Only `appName` is required. Sensible defaults cover most apps.

```dart
await LoggingService.init(
  LoggingConfig(
    appName: 'MyApp',
    // Files
    logFileName: 'myapp.log',
    crashLogFileName: 'myapp_crashes.log',
    logDirectory: null,                    // → documents/logs
    maxLogFileSize: 5 * 1024 * 1024,
    maxLogFiles: 5,
    maxTotalLogSize: 50 * 1024 * 1024,
    logsRetention: const Duration(days: 14),
    // Behavior
    enableAggregation: true,
    aggregationTimeout: const Duration(milliseconds: 100),
    minLogLevel: null,                     // DEBUG in debug, INFO in release
    bufferLimit: 2000,
    startNewSession: true,
    sessionStartExtra: '1.2.3',
    enableDefaultMasking: false,
    // Console
    enableConsole: true,
    enableConsoleInRelease: false,
    // Perf (IO platforms)
    useIsolateWriter: true,
    writeQueueCapacity: 500,
    perLevelQuotas: null,
    quotaWindow: const Duration(seconds: 60),
  ),
);
```

| Flag | Default | Meaning |
|------|---------|---------|
| `enableConsole` | `true` | ANSI console output |
| `enableConsoleInRelease` | `false` | Allow console in release (**info+** only; debug stays skipped) |
| `useIsolateWriter` | `true` | File append/rotate/zip on a dedicated isolate |
| `enableDefaultMasking` | `false` | Built-in email / bearer / JWT / password / api-key patterns |
| `startNewSession` | `true` | New `sid` on each `init` |

---

## Sessions

```dart
final sid = LoggingService.startSession(extra: 'resumed');
// LoggingService.sessionId
```

File lines keep a stable shape for UI colorizers:

```text
[2026-08-06T12:00:00.000Z] [INFO] [MyService] hello sid=s1_abc123
```

`[LEVEL]` is never replaced by the session id.

---

## Masking

Applied **before** console, stream, aggregation, and file write.

```dart
await LoggingService.init(
  LoggingConfig(appName: 'MyApp', enableDefaultMasking: true),
);

LoggingService.addMaskingRule(
  MaskingRule('super-secret', replacement: '[HIDDEN]'),
);
LoggingService.addMaskingRule(
  MaskingRule(r'sk_live_[A-Za-z0-9]+', isRegExp: true, replacement: '[KEY]'),
);
```

`formatLogsForGitHub` and exports use masked content.

---

## Live stream & LogViewer

```dart
LoggingService.stream.listen((LogRecord r) {
  // r.maskedMessage, r.levelName, r.component, r.sessionId, …
});

// In-app viewer (i18n-agnostic labels, including DEBUG+/INFO+/…; override via LogViewerLabels)
Navigator.of(context).push(
  MaterialPageRoute<void>(builder: (_) => const LogViewer()),
);
```

Web and memory-only mode feed the viewer from the ring buffer when files are unavailable.

---

## Files, export, search

```dart
await LoggingService.flush();                    // aggregation + write queue
final text = await LoggingService.getLogContent(maxLines: 500);
final path = await LoggingService.exportLogs();  // .txt bundle
final zip = await LoggingService.exportLogsZip(type: ExportType.all);
final hits = await LoggingService.searchLogs(keywords: ['ERROR', 'timeout']);
await LoggingService.clearLogs();
await LoggingService.clearLogsBefore(const Duration(days: 7));

final issueBody = await LoggingService.formatLogsForGitHub(
  'Steps to reproduce…',
  labels: const GitHubLogLabels(), // override headings for l10n
);
```

`getLogContent`, `searchLogs`, and exports flush for you. If you read raw files yourself after heavy logging, call `flush()` first.

---

## Console behavior

- Format: `[appName] [LEVEL] message` (ANSI: debug gray, info green, warning **blue**, error red)
- **Debug / profile:** on when `enableConsole` is true
- **Release:** off unless `enableConsoleInRelease: true`
- `enableConsoleInRelease` does **not** bring back `DEBUG` (hard skip + default min level INFO)
- `SEVERE` → file `[SEVERE]`, console `[ERROR]` (intentional parity with the old printer)

No `easy_logger` dependency — printing is internal.

---

## Aggregation

Similar `method(params)` messages (same component + level) are batched for the **file**. Unique messages still hit the console immediately. Errors and severe logs are never aggregated.

```text
[INFO] [AGGREGATED] fetch() called 12 times (id: 1, 2, 3 …)
```

---

## Isolate writer & backpressure

On IO platforms with `useIsolateWriter: true` (default), append / rotate / clear / zip run on a dedicated isolate so the UI isolate only enqueues work.

When the write queue is saturated:

- `debug` / `info` may be dropped
- `error` / `severe` are **never** dropped

Optional `perLevelQuotas` + `quotaWindow` add soft rate limits.

---

## Lifecycle

```dart
LoggingService.setMinLogLevel(LogLevel.warning);
LoggingService.setAggregationEnabled(false);

await LoggingService.flush();
await LoggingService.dispose();   // then init() may be called again
```

---

## Testing

```dart
setUp(() async {
  await LoggingService.init(
    const LoggingConfig(
      appName: 'Test',
      startNewSession: false,
      enableAggregation: false,
      enableConsole: false,
    ),
    store: MemoryLogFileStore(),
  );
});

tearDown(() async {
  await LoggingService.dispose();
});
```

`LoggingService.disableFileLogging()` also forces the memory store. Prefer injecting `MemoryLogFileStore` for deterministic tests.

---

## Example

**[Live demo — zyzto.github.io/Siglat](https://zyzto.github.io/Siglat/)**

The hosted catalog is the `example/` web build. CI deploys it after tests pass
on `main`.

A Riverpod-free catalog lives in [`example/`](example/) — `catalog.dart` (en / ar / ja / zh / es) and `app.dart` (theme + home). Sessions, masking, zip / GitHub export, live stream, and `LogViewer` chrome. Language is a flag menu; theme uses a circular reveal. Log payloads stay English.

The example is package-style (web only in-tree); analyze with:

```bash
cd example && flutter pub get && dart analyze --fatal-infos && flutter test
```

`example/test/screenshots_test.dart` writes viewer PNGs to [`screenshots/`](screenshots/).

To run on a device, generate the other platforms (`flutter create . --platforms=android,ios` inside `example/`). Details: [example/README.md](example/README.md).

Package tests:

```bash
dart analyze --fatal-infos && flutter test
```

---

## Branding

Logo wordmark set in [Baz](https://www.1001fonts.com/baz-font.html) by fakharia (SIL OFL). Font file: `assets/fonts/baz-Light.otf`.

---

## License

[MPL-2.0](LICENSE) — weak copyleft, commercial use allowed. Modified package files stay under MPL; your app can remain closed-source.
