import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

import 'log_file_store_base.dart';
import 'logging_levels.dart';

/// Serialized file store that runs IO on the calling isolate.
class QueuedLogFileStore implements LogFileStore {
  String? _logsDir;
  String _logFileName = 'app.log';
  String _crashLogFileName = 'app_crashes.log';
  int _maxLogFileSize = 5 * 1024 * 1024;
  int _maxLogFiles = 5;
  int _maxTotalLogSize = 50 * 1024 * 1024;

  File? _logFile;
  File? _crashLogFile;

  Future<void> _chain = Future.value();

  Future<T> _enqueue<T>(Future<T> Function() op) {
    final completer = Completer<T>();
    _chain = _chain.then((_) async {
      try {
        completer.complete(await op());
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  File get _log => _logFile!;
  File get _crash => _crashLogFile!;

  @override
  Future<void> open({
    required String logsDir,
    required String logFileName,
    required String crashLogFileName,
    required int maxLogFileSize,
    required int maxLogFiles,
    required int maxTotalLogSize,
    bool runStartupMaintenance = true,
  }) {
    return _enqueue(() async {
      _logsDir = logsDir;
      _logFileName = logFileName;
      _crashLogFileName = crashLogFileName;
      _maxLogFileSize = maxLogFileSize;
      _maxLogFiles = maxLogFiles;
      _maxTotalLogSize = maxTotalLogSize;

      final dir = Directory(logsDir);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      _logFile = File(p.join(logsDir, logFileName));
      _crashLogFile = File(p.join(logsDir, crashLogFileName));
      if (runStartupMaintenance) {
        await _rotateOnStartupUnlocked();
      }
    });
  }

  @override
  Future<void> append(String text) => _enqueue(() async {
        await _rotateIfNeededUnlocked();
        await _log.writeAsString(text, mode: FileMode.append, flush: true);
      });

  @override
  Future<void> appendCrash(String text) => _enqueue(() async {
        await _crash.writeAsString(text, mode: FileMode.append, flush: true);
      });

  @override
  Future<void> rotateIfNeeded() => _enqueue(_rotateIfNeededUnlocked);

  Future<void> _rotateIfNeededUnlocked() async {
    if (!await _log.exists()) return;
    final size = await _log.length();
    if (size > (_maxLogFileSize * 0.8)) {
      await _rotateUnlocked();
    }
  }

  @override
  Future<void> rotateOnStartup() => _enqueue(_rotateOnStartupUnlocked);

  Future<void> _rotateOnStartupUnlocked() async {
    if (_logFile == null) return;
    if (await _log.exists()) {
      var size = await _log.length();
      var count = 0;
      while (size > _maxLogFileSize && await _log.exists()) {
        if (++count > 20) {
          await _cleanupTotalSizeUnlocked();
          break;
        }
        await _rotateUnlocked();
        size = await _log.exists() ? await _log.length() : 0;
      }
      await _cleanupLargeRotatedUnlocked();
    }
    await _cleanupTotalSizeUnlocked();
  }

  Future<void> _rotateUnlocked() async {
    final logDir = Directory(_logsDir!);
    for (var i = _maxLogFiles - 1; i >= 1; i--) {
      final oldFile = File(p.join(logDir.path, '$_logFileName.$i'));
      final newFile = File(p.join(logDir.path, '$_logFileName.${i + 1}'));
      if (await oldFile.exists()) {
        if (i + 1 >= _maxLogFiles) {
          await _safeDelete(oldFile);
        } else {
          await _safeRename(oldFile, newFile);
        }
      }
    }
    if (await _log.exists()) {
      final rotated = File(p.join(logDir.path, '$_logFileName.1'));
      final ok = await _safeRename(_log, rotated);
      if (!ok) throw Exception('Failed to rotate current log file');
    }
    _logFile = File(p.join(logDir.path, _logFileName));
  }

  Future<void> _cleanupTotalSizeUnlocked() async {
    final logDir = Directory(_logsDir!);
    if (!await logDir.exists()) return;
    final files = <File>[];
    if (await _log.exists()) files.add(_log);
    for (var i = 1; i <= _maxLogFiles; i++) {
      final f = File(p.join(logDir.path, '$_logFileName.$i'));
      if (await f.exists()) files.add(f);
    }
    var total = 0;
    for (final f in files) {
      total += await f.length();
    }
    if (total <= _maxTotalLogSize) return;
    final withTime = <MapEntry<File, DateTime>>[];
    for (final f in files) {
      withTime.add(MapEntry(f, (await f.stat()).modified));
    }
    withTime.sort((a, b) => a.value.compareTo(b.value));
    for (final entry in withTime) {
      if (total <= _maxTotalLogSize) break;
      final size = await entry.key.length();
      if (await _safeDelete(entry.key)) total -= size;
    }
  }

  Future<void> _cleanupLargeRotatedUnlocked() async {
    final logDir = Directory(_logsDir!);
    for (var i = 1; i <= _maxLogFiles; i++) {
      final f = File(p.join(logDir.path, '$_logFileName.$i'));
      if (await f.exists() && await f.length() > _maxLogFileSize * 2) {
        await _safeDelete(f);
      }
    }
  }

  static Future<bool> _safeRename(File source, File target) async {
    try {
      if (await target.exists()) {
        try {
          await target.delete();
          await Future.delayed(const Duration(milliseconds: 10));
        } catch (_) {}
      }
      var retries = 3;
      while (retries > 0) {
        try {
          await source.rename(target.path);
          return true;
        } catch (_) {
          retries--;
          if (retries > 0) {
            await Future.delayed(Duration(milliseconds: 50 * (4 - retries)));
          } else {
            rethrow;
          }
        }
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> _safeDelete(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> clear() => _enqueue(() async {
        if (await _log.exists()) await _log.writeAsString('');
        if (await _crash.exists()) await _crash.writeAsString('');
        final logDir = Directory(_logsDir!);
        for (var i = 1; i <= _maxLogFiles; i++) {
          final f = File(p.join(logDir.path, '$_logFileName.$i'));
          await _safeDelete(f);
        }
      });

  @override
  Future<int> clearLogsBefore(Duration age) => _enqueue(() async {
        final cutoff = DateTime.now().subtract(age);
        var deleted = 0;
        final logDir = Directory(_logsDir!);
        for (var i = 1; i <= _maxLogFiles; i++) {
          final f = File(p.join(logDir.path, '$_logFileName.$i'));
          if (await f.exists()) {
            final m = (await f.stat()).modified;
            if (m.isBefore(cutoff) && await _safeDelete(f)) deleted++;
          }
        }
        return deleted;
      });

  Future<String> _readLastBytes(File file, int maxBytes) async {
    final size = await file.length();
    if (size == 0) return '';
    if (size <= maxBytes) return file.readAsString();
    final raf = await file.open();
    try {
      await raf.setPosition(size - maxBytes);
      final bytes = await raf.read(maxBytes);
      var text = String.fromCharCodes(bytes);
      final nl = text.indexOf('\n');
      if (nl > 0 && nl < text.length - 1) text = text.substring(nl + 1);
      return text;
    } finally {
      await raf.close();
    }
  }

  @override
  Future<String> readTail({int maxBytes = 5 * 1024 * 1024}) =>
      _enqueue(() async {
        if (_logFile == null || !await _log.exists()) return '';
        return _readLastBytes(_log, maxBytes);
      });

  @override
  Future<String> readCrashTail({int maxBytes = 1024 * 1024}) =>
      _enqueue(() async {
        if (_crashLogFile == null || !await _crash.exists()) return '';
        return _readLastBytes(_crash, maxBytes);
      });

  @override
  Future<String?> readCrashFull() => _enqueue(() async {
        if (_crashLogFile == null || !await _crash.exists()) return null;
        final s = await _crash.readAsString();
        return s.isEmpty ? null : s;
      });

  @override
  Future<String?> exportText({
    required String appName,
    required String exportDir,
  }) =>
      _enqueue(() async {
        final dir = Directory(exportDir);
        if (!await dir.exists()) await dir.create(recursive: true);
        final ts = DateTime.now().toIso8601String().replaceAll(':', '-');
        final out = File(p.join(exportDir, '${appName}_logs_$ts.txt'));
        final buffer = StringBuffer()
          ..writeln('$appName Logs Export')
          ..writeln('Generated: ${DateTime.now().toIso8601String()}')
          ..writeln('=' * 80)
          ..writeln('');
        if (await _log.exists()) {
          buffer.writeln('=== MAIN LOG ===');
          buffer.writeln(await _log.readAsString());
          buffer.writeln('');
        }
        if (await _crash.exists()) {
          buffer.writeln('=== CRASH LOG ===');
          buffer.writeln(await _crash.readAsString());
          buffer.writeln('');
        }
        for (var i = 1; i <= _maxLogFiles; i++) {
          final f = File(p.join(_logsDir!, '$_logFileName.$i'));
          if (await f.exists()) {
            buffer.writeln('=== ROTATED LOG $i ===');
            buffer.writeln(await f.readAsString());
            buffer.writeln('');
          }
        }
        await out.writeAsString(buffer.toString());
        return out.path;
      });

  @override
  Future<String?> exportZip({
    required String appName,
    required String exportDir,
    ExportType type = ExportType.all,
  }) =>
      _enqueue(() async {
        final dir = Directory(exportDir);
        if (!await dir.exists()) await dir.create(recursive: true);
        final ts = DateTime.now().toIso8601String().replaceAll(':', '-');
        final outPath = p.join(exportDir, '${appName}_logs_$ts.zip');
        final archive = Archive();

        Future<void> addFile(File f, String name) async {
          if (!await f.exists()) return;
          if (type == ExportType.today) {
            final m = (await f.stat()).modified;
            final now = DateTime.now();
            if (m.year != now.year || m.month != now.month || m.day != now.day) {
              return;
            }
          }
          final bytes = await f.readAsBytes();
          archive.addFile(ArchiveFile(name, bytes.length, bytes));
        }

        await addFile(_log, _logFileName);
        await addFile(_crash, _crashLogFileName);
        if (type == ExportType.all) {
          for (var i = 1; i <= _maxLogFiles; i++) {
            final f = File(p.join(_logsDir!, '$_logFileName.$i'));
            await addFile(f, '$_logFileName.$i');
          }
        }

        if (archive.isEmpty) return null;
        final encoded = ZipEncoder().encode(archive);
        await File(outPath).writeAsBytes(Uint8List.fromList(encoded), flush: true);
        return outPath;
      });

  @override
  Future<List<String>> search({
    required List<String> keywords,
    bool matchAll = false,
    int maxLines = 2000,
  }) =>
      _enqueue(() async {
        final lower = keywords.map((k) => k.toLowerCase()).toList();
        final hits = <String>[];

        Future<void> scan(File f) async {
          if (!await f.exists()) return;
          final content = await f.readAsString();
          for (final line in content.split('\n')) {
            if (line.trim().isEmpty) continue;
            final l = line.toLowerCase();
            final ok = matchAll
                ? lower.every(l.contains)
                : lower.any(l.contains);
            if (ok) hits.add(line);
            if (hits.length >= maxLines) return;
          }
        }

        await scan(_log);
        if (hits.length < maxLines) await scan(_crash);
        if (hits.length < maxLines) {
          for (var i = 1; i <= _maxLogFiles && hits.length < maxLines; i++) {
            await scan(File(p.join(_logsDir!, '$_logFileName.$i')));
          }
        }
        return hits;
      });

  @override
  Future<String?> getLogFilePath() async => _logFile?.path;

  @override
  Future<String?> getCrashLogFilePath() async => _crashLogFile?.path;

  @override
  Future<int> getLogFileSize() => _enqueue(() async {
        if (_logFile == null || !await _log.exists()) return 0;
        return _log.length();
      });

  @override
  Future<int> getCrashLogFileSize() => _enqueue(() async {
        if (_crashLogFile == null || !await _crash.exists()) return 0;
        return _crash.length();
      });

  @override
  Future<void> flush() => _enqueue(() async {});

  @override
  Future<void> dispose() => _enqueue(() async {
        _logFile = null;
        _crashLogFile = null;
        _logsDir = null;
      });
}
