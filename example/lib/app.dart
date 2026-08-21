import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_logging_service/flutter_logging_service.dart';

import 'catalog.dart';

enum ExamplePreviewLayout { mobile, desktop }

typedef _ExampleAction = ({
  ValueKey<String> key,
  IconData icon,
  String labelKey,
  VoidCallback onPressed,
});

class ExampleApp extends StatefulWidget {
  const ExampleApp({
    super.key,
    this.initialLanguage = 'en',
    this.initialThemeMode = ThemeMode.light,
  });

  final String initialLanguage;
  final ThemeMode initialThemeMode;

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  late String _language = widget.initialLanguage;
  late ThemeMode _themeMode = widget.initialThemeMode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: translateExample('app_title', _language),
      debugShowCheckedModeBanner: false,
      locale: Locale(_language),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: exampleTheme(Brightness.light),
      darkTheme: exampleTheme(Brightness.dark),
      themeMode: _themeMode,
      home: ExampleLogsPage(
        localeCode: _language,
        onToggleLanguage: () {
          setState(() => _language = _language == 'en' ? 'ar' : 'en');
        },
        onToggleTheme: () {
          setState(() {
            _themeMode = _themeMode == ThemeMode.dark
                ? ThemeMode.light
                : ThemeMode.dark;
          });
        },
      ),
    );
  }
}

class ExampleLogsPage extends StatefulWidget {
  const ExampleLogsPage({
    super.key,
    required this.localeCode,
    required this.onToggleLanguage,
    required this.onToggleTheme,
  });

  final String localeCode;
  final VoidCallback onToggleLanguage;
  final VoidCallback onToggleTheme;

  @override
  State<ExampleLogsPage> createState() => _ExampleLogsPageState();
}

class _ExampleLogsPageState extends State<ExampleLogsPage> {
  ExamplePreviewLayout _layout = ExamplePreviewLayout.mobile;
  String _status = '';
  int _viewerEpoch = 0;

  String t(String key) => translateExample(key, widget.localeCode);

  @override
  Widget build(BuildContext context) {
    final isMobile = _layout == ExamplePreviewLayout.mobile;
    final page = _buildScaffold(isMobile: isMobile);
    if (!isMobile || MediaQuery.sizeOf(context).width <= 420) return page;

    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: FittedBox(
          child: _PhoneFrame(child: page),
        ),
      ),
    );
  }

  Widget _buildScaffold({required bool isMobile}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(t('app_title')),
        actions: [
          IconButton(
            key: const ValueKey('layout_toggle'),
            tooltip: isMobile ? t('layout_desktop') : t('layout_mobile'),
            icon: Icon(
              isMobile ? Icons.desktop_windows_outlined : Icons.smartphone,
            ),
            onPressed: () {
              setState(() {
                _layout = isMobile
                    ? ExamplePreviewLayout.desktop
                    : ExamplePreviewLayout.mobile;
              });
            },
          ),
          IconButton(
            key: const ValueKey('theme_toggle'),
            tooltip: isDark ? t('theme_light') : t('theme_dark'),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            key: const ValueKey('language_toggle'),
            tooltip: t('language'),
            icon: const Icon(Icons.language),
            onPressed: widget.onToggleLanguage,
          ),
        ],
      ),
      body: isMobile ? _mobileBody() : _desktopBody(),
    );
  }

  Widget _mobileBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: _controlsCard(),
        ),
        Expanded(child: _viewer()),
      ],
    );
  }

  Widget _desktopBody() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: _controlsCard(key: const ValueKey('desktop_sidebar')),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(flex: 3, child: _viewer()),
      ],
    );
  }

  Widget _controlsCard({Key? key}) {
    final sid = LoggingService.sessionId ?? t('no_session');
    return Card(
      key: key,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${t('session')}: $sid',
              key: const ValueKey('session_label'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 2),
            Text(
              t('masking_note'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (_status.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(_status, key: const ValueKey('status_label')),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final action in _actions)
                  FilledButton.tonalIcon(
                    key: action.key,
                    onPressed: action.onPressed,
                    icon: Icon(action.icon, size: 18),
                    label: Text(t(action.labelKey)),
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<_ExampleAction> get _actions => [
            (
              key: const ValueKey('emit_logs'),
              icon: Icons.bug_report_outlined,
              labelKey: 'emit',
              onPressed: _emitLogs,
            ),
            (
              key: const ValueKey('new_session'),
              icon: Icons.refresh,
              labelKey: 'new_session',
              onPressed: _newSession,
            ),
            (
              key: const ValueKey('export_zip'),
              icon: Icons.archive_outlined,
              labelKey: 'export_zip',
              onPressed: _exportZip,
            ),
            (
              key: const ValueKey('github_issue'),
              icon: Icons.content_copy_outlined,
              labelKey: 'github',
              onPressed: _copyGithubBody,
            ),
            (
              key: const ValueKey('clear_logs'),
              icon: Icons.delete_outline,
              labelKey: 'clear',
              onPressed: _clear,
            ),
          ];

  Widget _viewer() {
    return LogViewer(
      key: ValueKey('log_viewer_$_viewerEpoch'),
      showAppBar: false,
      labels: viewerLabelsFor(widget.localeCode),
    );
  }

  void _emitLogs() {
    seedDemoLogs(includeMixin: true);
    setState(() => _status = t('logs_written'));
  }

  void _newSession() {
    final id = LoggingService.startSession(extra: 'manual');
    setState(() => _status = '${t('session_started')} $id');
  }

  Future<void> _exportZip() async {
    final path = await LoggingService.exportLogsZip();
    if (!mounted) return;
    setState(() {
      _status = path == null ? t('export_fail') : '${t('export_ok')}: $path';
    });
  }

  Future<void> _copyGithubBody() async {
    final body = await LoggingService.formatLogsForGitHub(t('github_steps'));
    await Clipboard.setData(ClipboardData(text: body));
    if (!mounted) return;
    setState(() => _status = t('copied'));
  }

  Future<void> _clear() async {
    await LoggingService.clearLogs();
    if (!mounted) return;
    setState(() {
      _status = t('logs_cleared');
      _viewerEpoch++;
    });
  }
}

class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({required this.child});

  static const size = Size(390, 844);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size.width,
      height: size.height,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: scheme.outline, width: 8),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.24),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(size: size),
          child: child,
        ),
      ),
    );
  }
}
