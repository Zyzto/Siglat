import 'log_record.dart';

/// Fixed-capacity ring buffer of [LogRecord]s (oldest evicted first).
class LogRingBuffer {
  LogRingBuffer({this.limit = 2000});

  int limit;
  final List<LogRecord> _records = [];

  int get length => _records.length;

  List<LogRecord> get records => List.unmodifiable(_records);

  void add(LogRecord record) {
    _records.add(record);
    while (_records.length > limit) {
      _records.removeAt(0);
    }
  }

  void clear() => _records.clear();

  /// Dump recent records as display lines (oldest first).
  String dump({int? maxLines}) {
    final list = maxLines != null && _records.length > maxLines
        ? _records.sublist(_records.length - maxLines)
        : _records;
    return list.map((r) => r.toDisplayLine()).join('\n');
  }
}
