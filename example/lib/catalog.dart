import 'package:material_ui/material_ui.dart';
import 'package:flutter_logging_service/flutter_logging_service.dart';

const exampleSeedColor = Color(0xFF8B6914);

/// Catalog copy for five locales. The package itself has no i18n.
/// Log payloads stay English.
const catalogTranslations = <String, Map<String, String>>{
  'en': {
    'app_title': 'Siglat',
    'session': 'Session',
    'no_session': '(none)',
    'emit': 'Sample logs',
    'new_session': 'New session',
    'export_zip': 'Zip',
    'github': 'Issue body',
    'clear': 'Clear',
    'masking_note': 'Email, password, and custom secrets are masked',
    'copied': 'Copied to clipboard',
    'export_ok': 'Exported',
    'export_fail': 'Export is unavailable on this platform',
    'logs_written': 'Wrote sample logs',
    'logs_cleared': 'Logs cleared',
    'session_started': 'Started',
    'github_steps': 'Steps to reproduce…',
    'layout_mobile': 'Mobile view',
    'layout_desktop': 'Desktop view',
    'theme': 'Theme',
    'theme_light': 'Light',
    'theme_dark': 'Dark',
    'language': 'Language',
    'viewer_title': 'Logs',
    'viewer_clear': 'Clear',
    'viewer_copy': 'Copy',
    'viewer_filter': 'Filter…',
    'viewer_live': 'Live',
    'viewer_empty': 'No log entries',
    'viewer_all': 'All',
    'viewer_debug_plus': 'DEBUG+',
    'viewer_info_plus': 'INFO+',
    'viewer_warning_plus': 'WARNING+',
    'viewer_error_plus': 'ERROR+',
    'dismiss_menu': 'Dismiss language menu',
    'github_not_initialized': '_LoggingService not initialized_',
    'github_web_logs': '### Logs (web / memory)',
    'github_empty': '(empty)',
    'github_main_log': '### Main Log (last {count} lines)',
    'github_crash_log': '### Crash Log',
  },
  'ar': {
    'app_title': 'سجلات',
    'session': 'الجلسة',
    'no_session': '(لا توجد)',
    'emit': 'سجلات تجريبية',
    'new_session': 'جلسة جديدة',
    'export_zip': 'Zip',
    'github': 'بلاغ',
    'clear': 'مسح',
    'masking_note': 'يُحجب البريد وكلمة المرور والأسرار المخصصة',
    'copied': 'نُسخ إلى الحافظة',
    'export_ok': 'تم التصدير',
    'export_fail': 'التصدير غير متاح على هذه المنصة',
    'logs_written': 'كُتبت سجلات تجريبية',
    'logs_cleared': 'مُسحت السجلات',
    'session_started': 'بدأت',
    'github_steps': 'خطوات إعادة الإظهار…',
    'layout_mobile': 'عرض الجوال',
    'layout_desktop': 'عرض سطح المكتب',
    'theme': 'المظهر',
    'theme_light': 'فاتح',
    'theme_dark': 'داكن',
    'language': 'اللغة',
    'viewer_title': 'السجلات',
    'viewer_clear': 'مسح',
    'viewer_copy': 'نسخ',
    'viewer_filter': 'صفِّ السجلات…',
    'viewer_live': 'مباشر',
    'viewer_empty': 'لا توجد سجلات',
    'viewer_all': 'الكل',
    'viewer_debug_plus': 'DEBUG+',
    'viewer_info_plus': 'INFO+',
    'viewer_warning_plus': 'WARNING+',
    'viewer_error_plus': 'ERROR+',
    'dismiss_menu': 'إغلاق قائمة اللغة',
    'github_not_initialized': '_لم تُهيأ LoggingService_',
    'github_web_logs': '### السجلات (ويب / ذاكرة)',
    'github_empty': '(فارغ)',
    'github_main_log': '### السجل الرئيسي (آخر {count} أسطر)',
    'github_crash_log': '### سجل الأعطال',
  },
  'ja': {
    'app_title': 'Siglat',
    'session': 'セッション',
    'no_session': '（なし）',
    'emit': 'サンプルログ',
    'new_session': '新しいセッション',
    'export_zip': 'Zip',
    'github': 'Issue本文',
    'clear': '消去',
    'masking_note': 'メール、パスワード、カスタムシークレットはマスクされます',
    'copied': 'クリップボードにコピーしました',
    'export_ok': '書き出しました',
    'export_fail': 'このプラットフォームでは書き出せません',
    'logs_written': 'サンプルログを書きました',
    'logs_cleared': 'ログを消去しました',
    'session_started': '開始',
    'github_steps': '再現手順…',
    'layout_mobile': 'モバイル表示',
    'layout_desktop': 'デスクトップ表示',
    'theme': 'テーマ',
    'theme_light': 'ライト',
    'theme_dark': 'ダーク',
    'language': '言語',
    'viewer_title': 'ログ',
    'viewer_clear': '消去',
    'viewer_copy': 'コピー',
    'viewer_filter': '絞り込み…',
    'viewer_live': 'ライブ',
    'viewer_empty': 'ログがありません',
    'viewer_all': 'すべて',
    'viewer_debug_plus': 'DEBUG+',
    'viewer_info_plus': 'INFO+',
    'viewer_warning_plus': 'WARNING+',
    'viewer_error_plus': 'ERROR+',
    'dismiss_menu': '言語メニューを閉じる',
    'github_not_initialized': '_LoggingService が初期化されていません_',
    'github_web_logs': '### ログ（web / メモリ）',
    'github_empty': '（空）',
    'github_main_log': '### メインログ（末尾 {count} 行）',
    'github_crash_log': '### クラッシュログ',
  },
  'zh': {
    'app_title': 'Siglat',
    'session': '会话',
    'no_session': '（无）',
    'emit': '示例日志',
    'new_session': '新会话',
    'export_zip': 'Zip',
    'github': 'Issue 正文',
    'clear': '清除',
    'masking_note': '邮箱、密码和自定义密钥会被遮盖',
    'copied': '已复制到剪贴板',
    'export_ok': '已导出',
    'export_fail': '此平台无法导出',
    'logs_written': '已写入示例日志',
    'logs_cleared': '已清除日志',
    'session_started': '已开始',
    'github_steps': '复现步骤…',
    'layout_mobile': '手机视图',
    'layout_desktop': '桌面视图',
    'theme': '主题',
    'theme_light': '浅色',
    'theme_dark': '深色',
    'language': '语言',
    'viewer_title': '日志',
    'viewer_clear': '清除',
    'viewer_copy': '复制',
    'viewer_filter': '筛选…',
    'viewer_live': '实时',
    'viewer_empty': '暂无日志',
    'viewer_all': '全部',
    'viewer_debug_plus': 'DEBUG+',
    'viewer_info_plus': 'INFO+',
    'viewer_warning_plus': 'WARNING+',
    'viewer_error_plus': 'ERROR+',
    'dismiss_menu': '关闭语言菜单',
    'github_not_initialized': '_LoggingService 尚未初始化_',
    'github_web_logs': '### 日志（web / 内存）',
    'github_empty': '（空）',
    'github_main_log': '### 主日志（最近 {count} 行）',
    'github_crash_log': '### 崩溃日志',
  },
  'es': {
    'app_title': 'Siglat',
    'session': 'Sesión',
    'no_session': '(ninguna)',
    'emit': 'Registros de muestra',
    'new_session': 'Nueva sesión',
    'export_zip': 'Zip',
    'github': 'Cuerpo del issue',
    'clear': 'Borrar',
    'masking_note':
        'El correo, la contraseña y los secretos personalizados se ocultan',
    'copied': 'Copiado al portapapeles',
    'export_ok': 'Exportado',
    'export_fail': 'La exportación no está disponible en esta plataforma',
    'logs_written': 'Se escribieron registros de muestra',
    'logs_cleared': 'Registros borrados',
    'session_started': 'Iniciada',
    'github_steps': 'Pasos para reproducir…',
    'layout_mobile': 'Vista móvil',
    'layout_desktop': 'Vista de escritorio',
    'theme': 'Tema',
    'theme_light': 'Claro',
    'theme_dark': 'Oscuro',
    'language': 'Idioma',
    'viewer_title': 'Registros',
    'viewer_clear': 'Borrar',
    'viewer_copy': 'Copiar',
    'viewer_filter': 'Filtrar…',
    'viewer_live': 'En vivo',
    'viewer_empty': 'No hay registros',
    'viewer_all': 'Todos',
    'viewer_debug_plus': 'DEBUG+',
    'viewer_info_plus': 'INFO+',
    'viewer_warning_plus': 'WARNING+',
    'viewer_error_plus': 'ERROR+',
    'dismiss_menu': 'Cerrar el menú de idioma',
    'github_not_initialized': '_LoggingService no inicializado_',
    'github_web_logs': '### Registros (web / memoria)',
    'github_empty': '(vacío)',
    'github_main_log': '### Registro principal (últimas {count} líneas)',
    'github_crash_log': '### Registro de fallos',
  },
};

String translateCatalog(String key, String locale) {
  return catalogTranslations[locale]?[key] ??
      catalogTranslations['en']?[key] ??
      key;
}

/// Wrap Latin / technical tokens so RTL chrome does not reorder them.
String catalogIsolateLtr(String value) => '\u2066$value\u2069';

/// Keep emails, session ids, and paths LTR inside RTL chrome.
Widget catalogIsolateLabel(String data, TextStyle? style) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Text(
      data,
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
  );
}

CatalogLocale catalogLocaleByCode(String code) {
  for (final item in catalogLocales) {
    if (item.code == code) return item;
  }
  return catalogLocales.firstWhere((item) => item.code == 'en');
}

class CatalogLocale {
  const CatalogLocale({
    required this.code,
    required this.locale,
    required this.label,
    required this.flag,
    required this.shortCode,
  });

  final String code;
  final Locale locale;
  final String label;
  final String flag;
  final String shortCode;

  bool get isRtl => code == 'ar';
}

const catalogLocales = <CatalogLocale>[
  CatalogLocale(
    code: 'ar',
    locale: Locale('ar'),
    label: 'العربية',
    flag: '🇸🇦',
    shortCode: 'AR',
  ),
  CatalogLocale(
    code: 'en',
    locale: Locale('en'),
    label: 'English',
    flag: '🇬🇧',
    shortCode: 'EN',
  ),
  CatalogLocale(
    code: 'ja',
    locale: Locale('ja'),
    label: '日本語',
    flag: '🇯🇵',
    shortCode: 'JA',
  ),
  CatalogLocale(
    code: 'zh',
    locale: Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    label: '简体中文',
    flag: '🇨🇳',
    shortCode: 'ZH',
  ),
  CatalogLocale(
    code: 'es',
    locale: Locale('es'),
    label: 'Español',
    flag: '🇪🇸',
    shortCode: 'ES',
  ),
];

Locale catalogFlutterLocale(String code) {
  for (final item in catalogLocales) {
    if (item.code == code) return item.locale;
  }
  return const Locale('en');
}

Future<void> warmupCatalogLocale(String locale, {TextStyle? style}) async {
  final texts = catalogTranslations[locale];
  if (texts == null || texts.isEmpty) return;
  final painter = TextPainter(
    textDirection: locale == 'ar' ? TextDirection.rtl : TextDirection.ltr,
  );
  final resolved = style ?? const TextStyle(fontSize: 16, height: 1.3);
  for (final value in texts.values) {
    if (value.isEmpty) continue;
    painter.text = TextSpan(text: value, style: resolved);
    painter.layout(maxWidth: 480);
  }
  painter.dispose();
}

/// Gold seed kept for brand, with contrast overrides so outline / secondary
/// copy stay readable on cream and charcoal surfaces.
ThemeData catalogTheme(Brightness brightness) {
  const seed = exampleSeedColor;
  final base = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
  final scheme = switch (brightness) {
    Brightness.light => base.copyWith(
      onSurface: const Color(0xFF1F1708),
      onSurfaceVariant: const Color(0xFF534A3C),
      outline: const Color(0xFF7A6F5F),
      outlineVariant: const Color(0xFFC9BDAA),
      surface: const Color(0xFFFFF8F0),
      surfaceContainerLow: const Color(0xFFF7EFE3),
      surfaceContainerHigh: const Color(0xFFEDE3D4),
      surfaceContainerHighest: const Color(0xFFE7DCCB),
    ),
    Brightness.dark => base.copyWith(
      onSurface: const Color(0xFFF6EFE2),
      onSurfaceVariant: const Color(0xFFD0C4B4),
      outline: const Color(0xFFA89884),
      outlineVariant: const Color(0xFF5A5146),
      surface: const Color(0xFF16130F),
      surfaceContainerLow: const Color(0xFF221E18),
      surfaceContainerHigh: const Color(0xFF322C24),
      surfaceContainerHighest: const Color(0xFF3C352C),
    ),
  };
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: 'Roboto',
    fontFamilyFallback: const [
      'Baz',
      'Noto Naskh Arabic',
      'Noto Sans Arabic',
      'Noto Sans CJK JP',
      'Noto Sans JP',
      'Noto Sans SC',
      'Noto Sans CJK SC',
    ],
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: scheme.onSurface),
    ),
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: TextStyle(color: scheme.onSurfaceVariant),
      labelStyle: TextStyle(color: scheme.onSurfaceVariant),
    ),
  );
}

LogViewerLabels viewerLabelsFor(String locale) {
  String t(String key) => translateCatalog(key, locale);
  return LogViewerLabels(
    title: t('viewer_title'),
    clear: t('viewer_clear'),
    copy: t('viewer_copy'),
    filterHint: t('viewer_filter'),
    live: t('viewer_live'),
    empty: t('viewer_empty'),
    allLevels: t('viewer_all'),
    debugPlus: t('viewer_debug_plus'),
    infoPlus: t('viewer_info_plus'),
    warningPlus: t('viewer_warning_plus'),
    errorPlus: t('viewer_error_plus'),
  );
}

GitHubLogLabels githubLogLabelsFor(String locale) {
  String t(String key) => translateCatalog(key, locale);
  return GitHubLogLabels(
    notInitialized: t('github_not_initialized'),
    webLogs: t('github_web_logs'),
    empty: t('github_empty'),
    mainLog: t('github_main_log'),
    crashLog: t('github_crash_log'),
  );
}

/// Sample component used to show the [Loggable] mixin.
class SyncRepository with Loggable {
  void emitMixinSample() {
    logInfo('mixin trail from SyncRepository');
  }
}

void seedDemoLogs({bool includeMixin = false}) {
  LoggingService.info('User signed in', component: 'Auth');
  LoggingService.info(
    'email user@example.com password=hunter2',
    component: 'Auth',
  );
  LoggingService.info('payload super-secret leftover', component: 'Auth');
  LoggingService.warning('Slow network', component: 'Net');
  LoggingService.error('upload failed', component: 'Upload');
  LoggingService.severe('Uncaught failure', component: 'CrashHandler');
  if (includeMixin) {
    Log.info('static Log helper');
    SyncRepository().emitMixinSample();
  }
}

Future<void> bootExampleLogging({LogFileStore? store}) async {
  await LoggingService.dispose();
  await LoggingService.init(
    LoggingConfig(
      appName: 'Siglat',
      logFileName: 'siglat_example.log',
      crashLogFileName: 'siglat_example_crashes.log',
      maxLogFileSize: 2 * 1024 * 1024,
      maxLogFiles: 3,
      enableAggregation: false,
      enableDefaultMasking: true,
      sessionStartExtra: 'example-1.0.0',
      useIsolateWriter: store == null,
      enableConsole: store == null,
    ),
    store: store,
  );
  LoggingService.addMaskingRule(
    MaskingRule('super-secret', replacement: '[HIDDEN]'),
  );
  seedDemoLogs();
  await LoggingService.flush();
}
