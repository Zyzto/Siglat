import 'logging_levels.dart';

/// Tracks write-queue pressure and per-level quotas.
class LogBackpressure {
  LogBackpressure({
    this.queueCapacity = 500,
    this.perLevelQuotas,
    this.quotaWindow = const Duration(seconds: 60),
  });

  final int queueCapacity;
  final Map<int, int>? perLevelQuotas;
  final Duration quotaWindow;

  int _pending = 0;
  final Map<int, List<DateTime>> _windowHits = {};

  int get pending => _pending;

  void enqueue() => _pending++;

  void dequeue() {
    if (_pending > 0) _pending--;
  }

  void reset() {
    _pending = 0;
    _windowHits.clear();
  }

  /// Returns true if this log should be dropped under pressure.
  /// Never drops error/severe.
  bool shouldDrop(int level) {
    if (level >= LogLevel.error) return false;

    if (_pending >= queueCapacity && level <= LogLevel.info) {
      return true;
    }

    final quotas = perLevelQuotas;
    if (quotas == null) return false;
    final quota = quotas[level];
    if (quota == null) return false;

    final now = DateTime.now();
    final cutoff = now.subtract(quotaWindow);
    final hits = _windowHits.putIfAbsent(level, () => []);
    hits.removeWhere((t) => t.isBefore(cutoff));
    if (hits.length >= quota) return true;
    // Count only accepted (non-dropped) events toward the quota.
    hits.add(now);
    return false;
  }
}
