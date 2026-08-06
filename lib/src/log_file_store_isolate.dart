import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

import 'log_file_store_base.dart';
import 'log_file_store_io.dart';
import 'logging_levels.dart';

/// Write-offloaded [LogFileStore] using a dedicated IO isolate.
///
/// Reads run on the main isolate after [flush].
class IsolateLogFileStore implements LogFileStore {
  Isolate? _isolate;
  SendPort? _commands;
  ReceivePort? _responses;
  StreamSubscription<dynamic>? _responseSub;
  int _seq = 0;
  final Map<int, Completer<Object?>> _pending = {};

  late final QueuedLogFileStore _reader = QueuedLogFileStore();

  String? _logsDir;
  String _logFileName = 'app.log';
  String _crashLogFileName = 'app_crashes.log';
  bool _opened = false;

  Future<void> _chain = Future.value();

  Future<T> _enqueueMain<T>(Future<T> Function() op) {
    final c = Completer<T>();
    _chain = _chain.then((_) async {
      try {
        c.complete(await op());
      } catch (e, st) {
        c.completeError(e, st);
      }
    });
    return c.future;
  }

  Future<Object?> _rpc(String op, [Map<String, Object?> args = const {}]) {
    final id = ++_seq;
    final c = Completer<Object?>();
    _pending[id] = c;
    _commands!.send({'id': id, 'op': op, 'args': args});
    return c.future;
  }

  @override
  Future<void> open({
    required String logsDir,
    required String logFileName,
    required String crashLogFileName,
    required int maxLogFileSize,
    required int maxLogFiles,
    required int maxTotalLogSize,
    bool runStartupMaintenance = true,
  }) =>
      _enqueueMain(() async {
        if (_opened) {
          await _shutdownUnlocked();
        }

        _logsDir = logsDir;
        _logFileName = logFileName;
        _crashLogFileName = crashLogFileName;

        await _reader.open(
          logsDir: logsDir,
          logFileName: logFileName,
          crashLogFileName: crashLogFileName,
          maxLogFileSize: maxLogFileSize,
          maxLogFiles: maxLogFiles,
          maxTotalLogSize: maxTotalLogSize,
          runStartupMaintenance: false,
        );

        final ready = Completer<SendPort>();
        final responses = ReceivePort();
        _responses = responses;
        _responseSub = responses.listen((message) {
          if (message is SendPort) {
            if (!ready.isCompleted) ready.complete(message);
            return;
          }
          if (message is Map) {
            final id = message['id'] as int;
            final pending = _pending.remove(id);
            if (pending == null) return;
            if (message.containsKey('error')) {
              pending.completeError(StateError(message['error'].toString()));
            } else {
              pending.complete(message['result']);
            }
          }
        });

        _isolate = await Isolate.spawn(
          _isolateMain,
          responses.sendPort,
          debugName: 'siglat-log-io',
        );
        _commands = await ready.future;

        await _rpc('open', {
          'logsDir': logsDir,
          'logFileName': logFileName,
          'crashLogFileName': crashLogFileName,
          'maxLogFileSize': maxLogFileSize,
          'maxLogFiles': maxLogFiles,
          'maxTotalLogSize': maxTotalLogSize,
        });
        _opened = true;
      });

  @override
  Future<void> append(String text) =>
      _enqueueMain(() => _rpc('append', {'text': text}));

  @override
  Future<void> appendCrash(String text) =>
      _enqueueMain(() => _rpc('appendCrash', {'text': text}));

  @override
  Future<void> rotateIfNeeded() =>
      _enqueueMain(() => _rpc('rotateIfNeeded'));

  @override
  Future<void> rotateOnStartup() =>
      _enqueueMain(() => _rpc('rotateOnStartup'));

  @override
  Future<void> clear() => _enqueueMain(() => _rpc('clear'));

  @override
  Future<int> clearLogsBefore(Duration age) => _enqueueMain(() async {
        final result = await _rpc('clearLogsBefore', {
          'ageMs': age.inMilliseconds,
        });
        return (result as int?) ?? 0;
      });

  @override
  Future<String> readTail({int maxBytes = 5 * 1024 * 1024}) =>
      _enqueueMain(() async {
        await _rpc('flush');
        return _reader.readTail(maxBytes: maxBytes);
      });

  @override
  Future<String> readCrashTail({int maxBytes = 1024 * 1024}) =>
      _enqueueMain(() async {
        await _rpc('flush');
        return _reader.readCrashTail(maxBytes: maxBytes);
      });

  @override
  Future<String?> readCrashFull() => _enqueueMain(() async {
        await _rpc('flush');
        return _reader.readCrashFull();
      });

  @override
  Future<String?> exportText({
    required String appName,
    required String exportDir,
  }) =>
      _enqueueMain(() async {
        await _rpc('flush');
        return _reader.exportText(appName: appName, exportDir: exportDir);
      });

  @override
  Future<String?> exportZip({
    required String appName,
    required String exportDir,
    ExportType type = ExportType.all,
  }) =>
      _enqueueMain(() async {
        final result = await _rpc('exportZip', {
          'appName': appName,
          'exportDir': exportDir,
          'type': type.name,
        });
        return result as String?;
      });

  @override
  Future<List<String>> search({
    required List<String> keywords,
    bool matchAll = false,
    int maxLines = 2000,
  }) =>
      _enqueueMain(() async {
        await _rpc('flush');
        return _reader.search(
          keywords: keywords,
          matchAll: matchAll,
          maxLines: maxLines,
        );
      });

  @override
  Future<String?> getLogFilePath() async =>
      _logsDir == null ? null : p.join(_logsDir!, _logFileName);

  @override
  Future<String?> getCrashLogFilePath() async =>
      _logsDir == null ? null : p.join(_logsDir!, _crashLogFileName);

  @override
  Future<int> getLogFileSize() => _enqueueMain(() async {
        await _rpc('flush');
        return _reader.getLogFileSize();
      });

  @override
  Future<int> getCrashLogFileSize() => _enqueueMain(() async {
        await _rpc('flush');
        return _reader.getCrashLogFileSize();
      });

  @override
  Future<void> flush() => _enqueueMain(() => _rpc('flush'));

  Future<void> _shutdownUnlocked() async {
    if (_commands != null) {
      try {
        await _rpc('shutdown');
      } catch (_) {}
    }
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _commands = null;
    await _responseSub?.cancel();
    _responseSub = null;
    _responses?.close();
    _responses = null;
    for (final c in _pending.values) {
      if (!c.isCompleted) c.completeError(StateError('disposed'));
    }
    _pending.clear();
    _opened = false;
  }

  @override
  Future<void> dispose() => _enqueueMain(() async {
        await _shutdownUnlocked();
        await _reader.dispose();
      });
}

/// Isolate entrypoint — must be top-level.
void _isolateMain(SendPort mainSend) {
  final port = ReceivePort();
  mainSend.send(port.sendPort);

  String? logsDir;
  String logFileName = 'app.log';
  String crashLogFileName = 'app_crashes.log';
  int maxLogFileSize = 5 * 1024 * 1024;
  int maxLogFiles = 5;
  int maxTotalLogSize = 50 * 1024 * 1024;
  File? logFile;
  File? crashFile;

  Future<bool> safeRename(File source, File target) async {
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

  Future<bool> safeDelete(File file) async {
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

  Future<void> rotate() async {
    final dir = Directory(logsDir!);
    for (var i = maxLogFiles - 1; i >= 1; i--) {
      final oldFile = File(p.join(dir.path, '$logFileName.$i'));
      final newFile = File(p.join(dir.path, '$logFileName.${i + 1}'));
      if (await oldFile.exists()) {
        if (i + 1 >= maxLogFiles) {
          await safeDelete(oldFile);
        } else {
          await safeRename(oldFile, newFile);
        }
      }
    }
    if (await logFile!.exists()) {
      final rotated = File(p.join(dir.path, '$logFileName.1'));
      await safeRename(logFile!, rotated);
    }
    logFile = File(p.join(dir.path, logFileName));
  }

  Future<void> rotateIfNeeded() async {
    if (!await logFile!.exists()) return;
    if (await logFile!.length() > maxLogFileSize * 0.8) {
      await rotate();
    }
  }

  Future<void> cleanupTotal() async {
    final dir = Directory(logsDir!);
    final files = <File>[];
    if (await logFile!.exists()) files.add(logFile!);
    for (var i = 1; i <= maxLogFiles; i++) {
      final f = File(p.join(dir.path, '$logFileName.$i'));
      if (await f.exists()) files.add(f);
    }
    var total = 0;
    for (final f in files) {
      total += await f.length();
    }
    if (total <= maxTotalLogSize) return;
    final withTime = <MapEntry<File, DateTime>>[];
    for (final f in files) {
      withTime.add(MapEntry(f, (await f.stat()).modified));
    }
    withTime.sort((a, b) => a.value.compareTo(b.value));
    for (final e in withTime) {
      if (total <= maxTotalLogSize) break;
      final size = await e.key.length();
      if (await safeDelete(e.key)) total -= size;
    }
  }

  port.listen((message) async {
    if (message is! Map) return;
    final id = message['id'] as int;
    final op = message['op'] as String;
    final args = (message['args'] as Map?)?.cast<String, Object?>() ?? {};
    try {
      Object? result;
      switch (op) {
        case 'open':
          logsDir = args['logsDir'] as String;
          logFileName = args['logFileName'] as String;
          crashLogFileName = args['crashLogFileName'] as String;
          maxLogFileSize = args['maxLogFileSize'] as int;
          maxLogFiles = args['maxLogFiles'] as int;
          maxTotalLogSize = args['maxTotalLogSize'] as int;
          final dir = Directory(logsDir!);
          if (!await dir.exists()) await dir.create(recursive: true);
          logFile = File(p.join(logsDir!, logFileName));
          crashFile = File(p.join(logsDir!, crashLogFileName));
          // startup rotate
          if (await logFile!.exists()) {
            var size = await logFile!.length();
            var count = 0;
            while (size > maxLogFileSize && await logFile!.exists()) {
              if (++count > 20) {
                await cleanupTotal();
                break;
              }
              await rotate();
              size = await logFile!.exists() ? await logFile!.length() : 0;
            }
          }
          await cleanupTotal();
          break;
        case 'append':
          await rotateIfNeeded();
          await logFile!.writeAsString(
            args['text'] as String,
            mode: FileMode.append,
            flush: true,
          );
          break;
        case 'appendCrash':
          await crashFile!.writeAsString(
            args['text'] as String,
            mode: FileMode.append,
            flush: true,
          );
          break;
        case 'rotateIfNeeded':
          await rotateIfNeeded();
          break;
        case 'rotateOnStartup':
          if (await logFile!.exists() &&
              await logFile!.length() > maxLogFileSize) {
            await rotate();
          }
          await cleanupTotal();
          break;
        case 'clear':
          if (await logFile!.exists()) await logFile!.writeAsString('');
          if (await crashFile!.exists()) await crashFile!.writeAsString('');
          for (var i = 1; i <= maxLogFiles; i++) {
            await safeDelete(File(p.join(logsDir!, '$logFileName.$i')));
          }
          break;
        case 'clearLogsBefore':
          final ageMs = args['ageMs'] as int;
          final cutoff =
              DateTime.now().subtract(Duration(milliseconds: ageMs));
          var deleted = 0;
          for (var i = 1; i <= maxLogFiles; i++) {
            final f = File(p.join(logsDir!, '$logFileName.$i'));
            if (await f.exists() &&
                (await f.stat()).modified.isBefore(cutoff) &&
                await safeDelete(f)) {
              deleted++;
            }
          }
          result = deleted;
          break;
        case 'exportZip':
          final appName = args['appName'] as String;
          final exportDir = args['exportDir'] as String;
          final typeName = args['type'] as String? ?? 'all';
          final type = ExportType.values.firstWhere(
            (e) => e.name == typeName,
            orElse: () => ExportType.all,
          );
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
              if (m.year != now.year ||
                  m.month != now.month ||
                  m.day != now.day) {
                return;
              }
            }
            final bytes = await f.readAsBytes();
            archive.addFile(ArchiveFile(name, bytes.length, bytes));
          }

          await addFile(logFile!, logFileName);
          await addFile(crashFile!, crashLogFileName);
          if (type == ExportType.all) {
            for (var i = 1; i <= maxLogFiles; i++) {
              await addFile(
                File(p.join(logsDir!, '$logFileName.$i')),
                '$logFileName.$i',
              );
            }
          }
          if (archive.isEmpty) {
            result = null;
          } else {
            final encoded = ZipEncoder().encode(archive);
            await File(outPath)
                .writeAsBytes(Uint8List.fromList(encoded), flush: true);
            result = outPath;
          }
          break;
        case 'flush':
          break;
        case 'shutdown':
          mainSend.send({'id': id, 'result': null});
          port.close();
          return;
        default:
          throw StateError('Unknown op: $op');
      }
      mainSend.send({'id': id, 'result': result});
    } catch (e) {
      mainSend.send({'id': id, 'error': e.toString()});
    }
  });
}
