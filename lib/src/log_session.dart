import 'dart:math';

/// Manages logging session identifiers.
class LogSession {
  String? _sessionId;
  int _counter = 0;

  String? get id => _sessionId;

  /// Start a new session and return its id.
  String start({String? extra}) {
    _counter++;
    final rand = Random().nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
    final ts = DateTime.now().millisecondsSinceEpoch.toRadixString(16);
    _sessionId = 's${_counter}_$ts$rand';
    return _sessionId!;
  }

  void clear() {
    _sessionId = null;
    _counter = 0;
  }
}
