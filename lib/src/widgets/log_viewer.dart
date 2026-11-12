import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../log_record.dart';
import '../logging_levels.dart';
import '../logging_service.dart';

/// Labels for [LogViewer] (i18n-agnostic; override for localization).
///
/// Level tokens (`DEBUG+`, …) stay Latin by default so they match file
/// markers. Hosts can still replace every string, including those.
class LogViewerLabels {
  const LogViewerLabels({
    this.title = 'Logs',
    this.clear = 'Clear',
    this.copy = 'Copy',
    this.filterHint = 'Filter…',
    this.live = 'Live',
    this.empty = 'No log entries',
    this.allLevels = 'All',
    this.debugPlus = 'DEBUG+',
    this.infoPlus = 'INFO+',
    this.warningPlus = 'WARNING+',
    this.errorPlus = 'ERROR+',
  });

  final String title;
  final String clear;
  final String copy;
  final String filterHint;
  final String live;
  final String empty;
  final String allLevels;
  final String debugPlus;
  final String infoPlus;
  final String warningPlus;
  final String errorPlus;
}

/// Reusable in-app log viewer with level/keyword filters and optional live mode.
class LogViewer extends StatefulWidget {
  const LogViewer({
    super.key,
    this.labels = const LogViewerLabels(),
    this.live = true,
    this.initialMaxLines = 500,
    this.onClear,
    this.onCopy,
    this.showAppBar = true,
  });

  final LogViewerLabels labels;
  final bool live;
  final int initialMaxLines;
  final Future<void> Function()? onClear;
  final Future<void> Function(String content)? onCopy;
  final bool showAppBar;

  @override
  State<LogViewer> createState() => _LogViewerState();
}

class _LogViewerState extends State<LogViewer> {
  final List<LogRecord> _records = [];
  StreamSubscription<LogRecord>? _sub;
  String _filter = '';
  int? _levelFilter;
  bool _live = true;
  final _scroll = ScrollController();
  final _filterController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _live = widget.live;
    _records.addAll(LoggingService.bufferedRecords);
    if (_live) {
      _sub = LoggingService.stream.listen((r) {
        if (!mounted) return;
        setState(() {
          _records.add(r);
          while (_records.length > widget.initialMaxLines * 2) {
            _records.removeAt(0);
          }
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scroll.hasClients) {
            _scroll.jumpTo(_scroll.position.maxScrollExtent);
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _scroll.dispose();
    _filterController.dispose();
    super.dispose();
  }

  List<LogRecord> get _filtered {
    return _records.where((r) {
      if (_levelFilter != null && r.level < _levelFilter!) return false;
      if (_filter.isEmpty) return true;
      final q = _filter.toLowerCase();
      return r.maskedMessage.toLowerCase().contains(q) ||
          (r.component?.toLowerCase().contains(q) ?? false) ||
          r.levelName.toLowerCase().contains(q);
    }).toList();
  }

  Color? _colorFor(LogRecord r, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    switch (r.level) {
      case LogLevel.debug:
        return dark ? const Color(0xFF8B949E) : const Color(0xFF57606A);
      case LogLevel.info:
        return dark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA);
      case LogLevel.warning:
        return dark ? const Color(0xFFD29922) : const Color(0xFF9A6700);
      case LogLevel.error:
      case LogLevel.severe:
        return dark ? const Color(0xFFF85149) : const Color(0xFFCF222E);
      default:
        return null;
    }
  }

  Future<void> _copy() async {
    final text = _filtered.map((r) => r.toDisplayLine()).join('\n');
    if (widget.onCopy != null) {
      await widget.onCopy!(text);
    } else {
      await Clipboard.setData(ClipboardData(text: text));
    }
  }

  Future<void> _clear() async {
    if (widget.onClear != null) {
      await widget.onClear!();
    } else {
      await LoggingService.clearLogs();
    }
    setState(() => _records.clear());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filtered;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilterChip(
                label: Text(widget.labels.live),
                tooltip: widget.labels.live,
                selected: _live,
                onSelected: (v) {
                  setState(() => _live = v);
                  _sub?.cancel();
                  if (v) {
                    _sub = LoggingService.stream.listen((r) {
                      if (!mounted) return;
                      setState(() => _records.add(r));
                    });
                  }
                },
              ),
              Semantics(
                label: widget.labels.allLevels,
                button: true,
                child: DropdownButton<int?>(
                  value: _levelFilter,
                  hint: Text(widget.labels.allLevels),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(widget.labels.allLevels),
                    ),
                    DropdownMenuItem(
                      value: LogLevel.debug,
                      child: Text(widget.labels.debugPlus),
                    ),
                    DropdownMenuItem(
                      value: LogLevel.info,
                      child: Text(widget.labels.infoPlus),
                    ),
                    DropdownMenuItem(
                      value: LogLevel.warning,
                      child: Text(widget.labels.warningPlus),
                    ),
                    DropdownMenuItem(
                      value: LogLevel.error,
                      child: Text(widget.labels.errorPlus),
                    ),
                  ],
                  onChanged: (v) => setState(() => _levelFilter = v),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 160, maxWidth: 280),
                child: Semantics(
                  label: widget.labels.filterHint,
                  textField: true,
                  child: TextField(
                    controller: _filterController,
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: widget.labels.filterHint,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (v) => setState(() => _filter = v),
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _copy,
                icon: const Icon(Icons.copy, size: 18),
                label: Text(widget.labels.copy),
              ),
              TextButton.icon(
                onPressed: _clear,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: Text(widget.labels.clear),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: theme.colorScheme.surfaceContainerHighest,
            child: filtered.isEmpty
                ? Center(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(widget.labels.empty),
                    ),
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(8),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final r = filtered[index];
                      return Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          r.toDisplayLine(),
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            color:
                                _colorFor(r, theme.brightness) ??
                                theme.colorScheme.onSurface,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );

    if (!widget.showAppBar) return body;

    return Scaffold(
      appBar: AppBar(title: Text(widget.labels.title)),
      body: body,
    );
  }
}
