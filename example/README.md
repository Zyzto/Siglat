# Siglat example

Catalog of `package:flutter_logging_service` in five locales (en, ar, ja, zh,
es) — `example/lib/app.dart`, `catalog.dart`. Sessions, masking, zip / GitHub
export, live stream, and `LogViewer` chrome. Language is a flag menu; theme
uses a circular reveal. Log payloads stay English.

Live: [zyzto.github.io/Siglat](https://zyzto.github.io/Siglat/)

`web/` is in-tree for GitHub Pages. A green [CI](../.github/workflows/test.yml)
run on `main` builds `example/` (`flutter build web --release --base-href /Siglat/`)
and deploys that site. **Run workflow** on CI republishes the same path.
Other platforms are not generated, so `flutter run` on a device needs
`flutter create .` first.

## Analyze

```bash
cd example
flutter pub get
dart analyze --fatal-infos
```

## Tests and screenshots

```bash
cd example
flutter test
```

`test/screenshots_test.dart` renders the viewer and writes PNGs to
[`../screenshots/`](../screenshots/) for the package READMEs.

## Web

```bash
cd example
flutter pub get
flutter build web --release --base-href /Siglat/
```

## Run on a device (optional)

Generate the other platforms first, then run:

```bash
cd example
flutter create . --project-name logging_example --platforms=android,ios
flutter pub get
flutter run
```

## What it shows

1. **Initialization** — `LoggingService.init` with masking and sessions (isolate writer on IO, memory store on web)
2. **APIs** — `LoggingService` components, plus `Log` / `Loggable` when you write sample logs
3. **Privacy** — default email / password masks plus a custom `super-secret` rule
4. **Live UI** — embedded `LogViewer` with localized `LogViewerLabels` (including level filters)
5. **Sessions** — start a new `sid` without breaking `[LEVEL]` markers
6. **Export** — zip bundle and GitHub issue body (masked)
7. **Layout + language + theme** — desktop/mobile, flag menu, and circular theme reveal in one pill
