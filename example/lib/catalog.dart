import 'package:flutter/material.dart';
import 'package:flutter_logging_service/flutter_logging_service.dart';

const exampleSeedColor = Color(0xFF8B6914);

/// Bilingual chrome for the example (log payloads stay English).
const exampleTranslations = <String, Map<String, String>>{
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
    'theme_light': 'Light theme',
    'theme_dark': 'Dark theme',
    'language': 'Language',
    'viewer_title': 'Logs',
    'viewer_clear': 'Clear',
    'viewer_copy': 'Copy',
    'viewer_filter': 'Filter…',
    'viewer_live': 'Live',
    'viewer_empty': 'No log entries',
    'viewer_all': 'All',
  },
  'ar': {
    'app_title': 'سجلات',
    'session': 'الجلسة',
    'no_session': '(لا توجد)',
    'emit': 'سجلات تجريبية',
    'new_session': 'جلسة جديدة',
    'export_zip': 'zip',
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
    'theme_light': 'سمة فاتحة',
    'theme_dark': 'سمة داكنة',
    'language': 'اللغة',
    'viewer_title': 'السجلات',
    'viewer_clear': 'مسح',
    'viewer_copy': 'نسخ',
    'viewer_filter': 'صفِّ السجلات...',
    'viewer_live': 'مباشر',
    'viewer_empty': 'لا توجد سجلات',
    'viewer_all': 'الكل',
  },
};

String translateExample(String key, String locale) {
  return exampleTranslations[locale]?[key] ??
      exampleTranslations['en']?[key] ??
      key;
}

ThemeData exampleTheme(Brightness brightness) {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: exampleSeedColor,
      brightness: brightness,
    ),
    useMaterial3: true,
    fontFamily: 'Roboto',
    fontFamilyFallback: const ['Baz'],
  );
}

LogViewerLabels viewerLabelsFor(String locale) {
  String t(String key) => translateExample(key, locale);
  return LogViewerLabels(
    title: t('viewer_title'),
    clear: t('viewer_clear'),
    copy: t('viewer_copy'),
    filterHint: t('viewer_filter'),
    live: t('viewer_live'),
    empty: t('viewer_empty'),
    allLevels: t('viewer_all'),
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
