<!-- markdownlint-disable MD033 MD060 -->

<div dir="rtl" lang="ar">

<p align="center">
  <img src="assets/siglat-logo.svg" alt="سجلات" width="220" />
</p>

<h1 align="center">سجلات — Siglat</h1>

<p align="center">
  <span dir="ltr"><code>flutter_logging_service</code></span> · <span dir="ltr"><strong>siglat</strong></span><br/>
  رفيق تطبيقك في تتبّع الأحداث:<br/>
  ملفات ثابتة على الجهاز، أثرٌ للأعطال، جلسات واضحة، حماية للبيانات الحساسة، وبثّ لحظي مع عارض مدمج.
</p>

<p align="center">
  <a href="https://zyzto.github.io/Siglat/"><img alt="المثال الحي" src="https://img.shields.io/badge/live%20demo-zyzto.github.io%2FSiglat-8B6914?style=for-the-badge" /></a>
</p>

<p align="center">
  <a href="https://pub.dev/packages/flutter_logging_service"><img alt="pub.dev" src="https://img.shields.io/pub/v/flutter_logging_service.svg?style=flat-square&label=pub.dev&color=8B6914" /></a>
  <a href="https://github.com/Zyzto/Siglat"><img alt="repo" src="https://img.shields.io/badge/github-Zyzto%2FSiglat-C0C0C0?style=flat-square" /></a>
  <img alt="flutter" src="https://img.shields.io/badge/Flutter-%3E%3D3.0-C0C0C0?style=flat-square&logo=flutter&logoColor=white" />
  <a href="LICENSE"><img alt="license" src="https://img.shields.io/badge/license-MPL--2.0-8B6914?style=flat-square" /></a>
</p>

<p align="center">
  <strong><a href="https://zyzto.github.io/Siglat/">المثال الحي</a></strong>
  — افتح كتالوج المثال في المتصفح<br/>
  <a href="https://zyzto.github.io/Siglat/"><span dir="ltr">zyzto.github.io/Siglat</span></a>
</p>

<p align="center">
  <a href="https://zyzto.github.io/Siglat/">المثال الحي</a> ·
  <a href="#التثبيت">Install</a> ·
  <a href="#ابدأ-في-دقائق">Quick start</a> ·
  <a href="#لقطات">لقطات</a> ·
  <a href="#ماذا-تقدّم">Features</a> ·
  <a href="#جرّب-المثال">Example</a> ·
  <a href="CHANGELOG.md">Changelog</a> ·
  <a href="#الرخصة">الرخصة</a>
  <br/>
  <a href="README.md"><span dir="ltr">English</span></a>
</p>

<p align="center">
  الاسم من العربية: <strong>سجلات</strong> جمع <em>سَجِلّ</em> — ما يُقيَّد فيه من أحداث.<br/>
  والاسم اللاتيني <span dir="ltr"><strong>siglat</strong></span> مأخوذ منه.
</p>

</div>

---

<div dir="rtl" lang="ar">

يتطلب الإصدار 1.0 كلاً من Flutter 3.50 وDart 3.14، ويستخدم
`package:material_ui/material_ui.dart`. يجب ترحيل استيرادات Material وأنواع
السمات في التطبيق المضيف مع الحزم؛ أنواع SDK القديمة غير قابلة للتبادل.

## لماذا سجلات؟

يبدأ كثيرٌ من تطبيقات Flutter بـ <span dir="ltr">`print`</span> أو <span dir="ltr">`debugPrint`</span>… ثم يجيء وقت الحاجة الحقيقية:

- أثرٌ يبقى بعد إغلاق التطبيق
- ملف مستقل لانهيارات التطبيق
- حماية أرقام الهوية والبريد والمفاتيح قبل أي مشاركة
- تصدير سريع يرافق بلاغ الخطأ

**سجلات** تجمع ذلك كلّه في حزمة واحدة، من دون الحاجة إلى حزمة طرفية منفصلة. الطباعة الملوّنة مدمجة؛ أما إرسال السجلات إلى خادمٍ خارجي فيبقى قرار تطبيقك. وتجري كتابة الملفات خارج خيط الواجهة، كي تبقى الشاشة سلسةً لا تتجمّد.

على <span dir="ltr">pub.dev</span>: <span dir="ltr">[`flutter_logging_service`](https://pub.dev/packages/flutter_logging_service)</span> · المستودع: <span dir="ltr">[Zyzto/Siglat](https://github.com/Zyzto/Siglat)</span>

</div>

---

<div dir="rtl" lang="ar">

## لقطات

</div>

<p align="center">
  <a href="https://zyzto.github.io/Siglat/">
    <img src="screenshots/viewer-ar.png" alt="عارض السجلات (العربية) — المثال الحي" width="180" />
    <img src="screenshots/viewer-en.png" alt="عارض السجلات (الإنجليزية) — المثال الحي" width="180" />
    <img src="screenshots/filter-ar.png" alt="تصفية error — المثال الحي" width="180" />
  </a>
</p>

<p align="center">
  <sub>العربية · الإنجليزية · تصفية — خمس لغات في <a href="https://zyzto.github.io/Siglat/">المثال الحي</a></sub>
</p>

<details>
<summary>السمة الداكنة</summary>

<p align="center">
  <img src="screenshots/viewer-ar-dark.png" alt="عارض السجلات، داكن (العربية)" width="140" />
  <img src="screenshots/viewer-en-dark.png" alt="عارض السجلات، داكن (الإنجليزية)" width="140" />
  <img src="screenshots/filter-en.png" alt="تصفية error (الإنجليزية)" width="140" />
</p>

<p align="center">
  <sub>العربية داكن · الإنجليزية داكن · تصفية إنجليزية</sub>
</p>

</details>

<div dir="rtl" lang="ar">

من كتالوج <span dir="ltr"><a href="example/"><code>example/</code></a></span> (<span dir="ltr"><code>flutter test test/screenshots_test.dart</code></span>).

</div>

---

<div dir="rtl" lang="ar">

## ماذا تقدّم؟

| المجال | التفاصيل |
| --- | --- |
| **التخزين** | ملف رئيسي يتدوّر عند الامتلاء، وملف أعطال منفصل، مع حدود للحجم والعمر |
| **الطرفية** | ألوان ANSI؛ صامتة في <span dir="ltr">`release`</span> ما لم تفعّلها أنت |
| **واجهات الاستخدام** | <span dir="ltr">`Log`</span> أو <span dir="ltr">`Loggable`</span> أو <span dir="ltr">`LoggingService`</span> مباشرةً |
| **الجلسة** | معرّف <span dir="ltr">`sid`</span> على أسطر الملف دون كسر تنسيق <span dir="ltr">`[LEVEL]`</span> |
| **الخصوصية** | قواعد إخفاء جاهزة اختيارية، وأخرى مخصّصة عبر <span dir="ltr">`MaskingRule`</span> |
| **المتابعة اللحظية** | <span dir="ltr">`stream`</span> + ذاكرة حلقية + عنصر <span dir="ltr">`LogViewer`</span> |
| **التصدير** | نص، zip، بحث بالكلمات، ونص جاهز لقضية GitHub |
| **الاستقرار** | كاتب على <span dir="ltr">`isolate`</span>، طابور كتابة، وحدود عند الضغط العالي |

تعمل كاملًا على Android وiOS وLinux وmacOS وWindows. على الويب: الطرفية والذاكرة فقط (من دون كاتب ملفات على <span dir="ltr">`isolate`</span>).

</div>

---

<div dir="rtl" lang="ar">

## التثبيت

</div>

```yaml
dependencies:
  flutter_logging_service: ^1.0.0
```

```bash
flutter pub add flutter_logging_service
```

```dart
import 'package:flutter_logging_service/flutter_logging_service.dart';
```

---

<div dir="rtl" lang="ar">

## ابدأ في دقائق

هيّئ الخدمة قبل أي جزءٍ آخر من تطبيقك يكتب في السجلات:

</div>

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await LoggingService.init(
    LoggingConfig(
      appName: 'MyApp',
      enableDefaultMasking: true,
      sessionStartExtra: '1.2.3',
    ),
  );

  runApp(const MyApp());
}
```

<div dir="rtl" lang="ar">

ثم سجّل كما اعتدت:

</div>

```dart
Log.info('User signed in');
Log.warning('Slow network', error: e, stackTrace: st);
Log.severe('Uncaught failure', error: e, stackTrace: st);

await LoggingService.exportLogsZip();
```

---

<div dir="rtl" lang="ar">

## ثلاث طرق للكتابة

### الأسرع: Log

في <span dir="ltr">`debug`</span> و<span dir="ltr">`profile`</span> يستنتج اسم المكوّن من مكدّس الاستدعاء. أما في <span dir="ltr">`release`</span> فيُتخطّى تحليل المكدّس؛ إن رغبت باسمٍ ثابت فاستعن بـ <span dir="ltr">`Loggable`</span>.

</div>

```dart
Log.debug('cache miss');
Log.info('synced 12 rows');
Log.error('upload failed', error: e, stackTrace: st);
```

<div dir="rtl" lang="ar">

### داخل الصنف: Loggable

يُستمدّ الاسم من <span dir="ltr">`runtimeType`</span> بتكلفةٍ خفيفة حتى في الإنتاج.

</div>

```dart
class ExpenseRepository with Loggable {
  Future<void> save() async {
    logInfo('saving expense');
    try {
      // …
    } catch (e, st) {
      logError('save failed', error: e, stackTrace: st);
    }
  }
}
```

<div dir="rtl" lang="ar">

### التحكّم الكامل: LoggingService

حدّد المكوّن بنفسك حين تحتاج وضوحًا تامًا:

</div>

```dart
LoggingService.info('route restored', component: 'Nav');
LoggingService.severe(
  'Flutter framework error',
  component: 'CrashHandler',
  error: details.exception,
  stackTrace: details.stack,
);
```

<div dir="rtl" lang="ar">

### مستويات الخطورة

| المستوى | متى؟ | ملاحظة |
| --- | --- | --- |
| <span dir="ltr">`DEBUG`</span> | تفاصيل التطوير | لا يظهر في <span dir="ltr">`release`</span> |
| <span dir="ltr">`INFO`</span> | مجرى العمل الطبيعي | الحد الأدنى الافتراضي في الإنتاج |
| <span dir="ltr">`WARNING`</span> | خلل يمكن تجاوزه | |
| <span dir="ltr">`ERROR`</span> | تعثّرت العملية وعولجت في الكود | لا يدخل التجميع |
| <span dir="ltr">`SEVERE`</span> | انهيار أو حالة حرجة | يُنسخ أيضًا إلى ملف الأعطال |

</div>

---

<div dir="rtl" lang="ar">

## الضبط

يكفي <span dir="ltr">`appName`</span> للانطلاق؛ وبقية الإعدادات تحمل قيمًا افتراضية عملية تناسب أغلب التطبيقات.

</div>

```dart
await LoggingService.init(
  LoggingConfig(
    appName: 'MyApp',
    logFileName: 'myapp.log',
    crashLogFileName: 'myapp_crashes.log',
    logDirectory: null,                    // documents/logs
    maxLogFileSize: 5 * 1024 * 1024,
    maxLogFiles: 5,
    maxTotalLogSize: 50 * 1024 * 1024,
    logsRetention: const Duration(days: 14),
    enableAggregation: true,
    aggregationTimeout: const Duration(milliseconds: 100),
    minLogLevel: null,
    bufferLimit: 2000,
    startNewSession: true,
    sessionStartExtra: '1.2.3',
    enableDefaultMasking: false,
    enableConsole: true,
    enableConsoleInRelease: false,
    useIsolateWriter: true,
    writeQueueCapacity: 500,
    perLevelQuotas: null,
    quotaWindow: const Duration(seconds: 60),
  ),
);
```

<div dir="rtl" lang="ar">

| الخيار | الافتراضي | الغرض |
| --- | --- | --- |
| <span dir="ltr">`enableConsole`</span> | <span dir="ltr">`true`</span> | الطباعة الملوّنة على الطرفية |
| <span dir="ltr">`enableConsoleInRelease`</span> | <span dir="ltr">`false`</span> | السماح بالطرفية في الإنتاج (من <span dir="ltr">info</span> فما فوق؛ و<span dir="ltr">debug</span> يبقى محجوبًا) |
| <span dir="ltr">`useIsolateWriter`</span> | <span dir="ltr">`true`</span> | إبعاد الكتابة عن خيط الواجهة |
| <span dir="ltr">`enableDefaultMasking`</span> | <span dir="ltr">`false`</span> | إخفاء الأنماط الشائعة: البريد والمفاتيح وكلمات المرور |
| <span dir="ltr">`startNewSession`</span> | <span dir="ltr">`true`</span> | جلسة جديدة مع كل <span dir="ltr">`init`</span> |

</div>

---

<div dir="rtl" lang="ar">

## الجلسات

</div>

```dart
final sid = LoggingService.startSession(extra: 'resumed');
```

<div dir="rtl" lang="ar">

يبقى شكل السطر ثابتًا كي تظلّ أدوات التلوين تعمل بسلاسة:

</div>

```text
[2026-08-06T12:00:00.000Z] [INFO] [MyService] hello sid=s1_abc123
```

<div dir="rtl" lang="ar">

يُلحق معرّف الجلسة في نهاية السطر، ولا يمسّ <span dir="ltr">`[LEVEL]`</span> أبدًا.

</div>

---

<div dir="rtl" lang="ar">

## حماية البيانات الحساسة

يجري الإخفاء قبل الطرفية والبثّ والتجميع وكتابة الملف. وكذلك تعتمد عليه دوال التصدير و<span dir="ltr">`formatLogsForGitHub`</span>.

</div>

```dart
await LoggingService.init(
  LoggingConfig(appName: 'MyApp', enableDefaultMasking: true),
);

LoggingService.addMaskingRule(
  MaskingRule('super-secret', replacement: '[HIDDEN]'),
);
LoggingService.addMaskingRule(
  MaskingRule(r'sk_live_[A-Za-z0-9]+', isRegExp: true, replacement: '[KEY]'),
);
```

---

<div dir="rtl" lang="ar">

## المتابعة داخل التطبيق

</div>

```dart
LoggingService.stream.listen((LogRecord r) {
  // r.maskedMessage, r.levelName, r.component, r.sessionId
});

Navigator.of(context).push(
  MaterialPageRoute<void>(builder: (_) => const LogViewer()),
);
```

<div dir="rtl" lang="ar">

خصّص التسميات عبر <span dir="ltr">`LogViewerLabels`</span> إن رغبت بواجهة عربية — بما فيها <span dir="ltr">`DEBUG+` / `INFO+` / `WARNING+` / `ERROR+`</span>. وأسطر السجل تبقى <span dir="ltr">LTR</span> حتى لا ينكسر الطابع الزمني في العربية. وعلى الويب — أو حين لا تتوفّر الملفات — يعتمد العارض على الذاكرة الحلقية.

</div>

---

<div dir="rtl" lang="ar">

## القراءة والتصدير والبحث

</div>

```dart
await LoggingService.flush();
final text = await LoggingService.getLogContent(maxLines: 500);
final path = await LoggingService.exportLogs();
final zip = await LoggingService.exportLogsZip(type: ExportType.all);
final hits = await LoggingService.searchLogs(keywords: ['ERROR', 'timeout']);
await LoggingService.clearLogs();
await LoggingService.clearLogsBefore(const Duration(days: 7));

final issueBody = await LoggingService.formatLogsForGitHub(
  'خطوات إعادة المشكلة…',
);
```

<div dir="rtl" lang="ar">

تستدعي دوال القراءة والبحث والتصدير <span dir="ltr">`flush`</span> تلقائيًا. وإن قرأت الملفات بنفسك بعد نشاطٍ كثيف، فادعُ <span dir="ltr">`flush()`</span> أولًا.

</div>

---

<div dir="rtl" lang="ar">

## الطرفية

- الشكل: <span dir="ltr">`[appName] [LEVEL] message`</span>
- الألوان: رمادي للتطوير / أخضر للمعلومات / **أزرق للتحذير** / أحمر للأخطاء
- في التطوير: تعمل مع <span dir="ltr">`enableConsole`</span>
- في الإنتاج: صامتة إلا إذا فعّلت <span dir="ltr">`enableConsoleInRelease`</span>
- <span dir="ltr">`DEBUG`</span> يبقى محجوبًا في الإنتاج حتى مع الطرفية
- <span dir="ltr">`SEVERE`</span> في الملف كما هو، وفي الطرفية يظهر كـ <span dir="ltr">`ERROR`</span>

لا حاجة لحزمة طباعة خارجية؛ الطرفية جزء من الحزمة.

</div>

---

<div dir="rtl" lang="ar">

## دمج الرسائل المتكررة

إذا تكرّر النداء نفسه من المكوّن والمستوى ذاتهما، يُلخَّص في **الملف**. أما الرسائل الفريدة فتصل إلى الطرفية فورًا. ورسائل <span dir="ltr">`error`</span> و<span dir="ltr">`severe`</span> لا تُدمَج أبدًا.

</div>

```text
[INFO] [AGGREGATED] fetch() called 12 times (id: 1, 2, 3 …)
```

---

<div dir="rtl" lang="ar">

## الكتابة خارج خيط الواجهة

مع <span dir="ltr">`useIsolateWriter`</span> (الوضع الافتراضي على منصّات الملفات) تجري الإضافة والتدوير والمسح والضغط على <span dir="ltr">`isolate`</span> مستقل، فيكتفي خيط الواجهة بإرسال العمل إلى الطابور.

إذا امتلأ الطابور:

- قد تُسقَط رسائل <span dir="ltr">`debug`</span> و<span dir="ltr">`info`</span>
- لا تُسقَط <span dir="ltr">`error`</span> ولا <span dir="ltr">`severe`</span>

ويمكنك إضافة حدود ليّنة للمعدّل عبر <span dir="ltr">`perLevelQuotas`</span> و<span dir="ltr">`quotaWindow`</span>.

</div>

---

<div dir="rtl" lang="ar">

## دورة الحياة

</div>

```dart
LoggingService.setMinLogLevel(LogLevel.warning);
LoggingService.setAggregationEnabled(false);

await LoggingService.flush();
await LoggingService.dispose();
```

<div dir="rtl" lang="ar">

بعد <span dir="ltr">`dispose`</span> يمكنك استدعاء <span dir="ltr">`init`</span> من جديد متى شئت.

</div>

---

<div dir="rtl" lang="ar">

## في الاختبارات

</div>

```dart
setUp(() async {
  await LoggingService.init(
    const LoggingConfig(
      appName: 'Test',
      startNewSession: false,
      enableAggregation: false,
      enableConsole: false,
    ),
    store: MemoryLogFileStore(),
  );
});

tearDown(() async {
  await LoggingService.dispose();
});
```

<div dir="rtl" lang="ar">

فضّل حقن <span dir="ltr">`MemoryLogFileStore`</span> للاختبارات الحتمية. ويُجبر <span dir="ltr">`LoggingService.disableFileLogging()`</span> المخزن الذاكري كذلك.

</div>

---

<div dir="rtl" lang="ar">

## جرّب المثال

<strong><a href="https://zyzto.github.io/Siglat/">المثال الحي — <span dir="ltr">zyzto.github.io/Siglat</span></a></strong>

الكتالوج المستضاف هو بناء ويب <span dir="ltr"><code>example/</code></span>. التكامل المستمر ينشره بعد نجاح الاختبارات على <span dir="ltr">main</span>.

كتالوج بلا Riverpod في <span dir="ltr"><a href="example/"><code>example/</code></a></span> — <span dir="ltr"><code>catalog.dart</code></span> (نصوص <span dir="ltr">en / ar / ja / zh / es</span>) و<span dir="ltr"><code>app.dart</code></span>. جلسات، وحماية للبيانات الحساسة، وتصدير zip / GitHub، وبثّ لحظي، وواجهة <span dir="ltr"><code>LogViewer</code></span>. قائمة اللغة بأعلام، وتغيير السمة بدائرة متوسّعة. نصوص السجلات تبقى إنجليزية.

المثال بأسلوب package (web فقط في المستودع)؛ حلّل بـ:

</div>

```bash
cd example && flutter pub get && dart analyze --fatal-infos && flutter test
```

<div dir="rtl" lang="ar">

<span dir="ltr"><code>example/test/screenshots_test.dart</code></span> يكتب صور العارض إلى <span dir="ltr"><a href="screenshots/"><code>screenshots/</code></a></span>.

للتشغيل على جهاز، ولّد platforms الأخرى أولاً (<span dir="ltr"><code>flutter create . --platforms=android,ios</code></span> داخل <span dir="ltr"><code>example/</code></span>). التفاصيل: <span dir="ltr"><a href="example/README.md">example/README.md</a></span>.

اختبارات الحزمة:

</div>

```bash
dart analyze --fatal-infos && flutter test
```

---

<div dir="rtl" lang="ar">

## العلامة

كُتبت كلمة الشعار بخط <a href="https://www.1001fonts.com/baz-font.html"><span dir="ltr"><strong>Baz</strong></span></a> لـ fakharia (رخصة <span dir="ltr">SIL OFL</span>). الملف: <span dir="ltr"><code>assets/fonts/baz-Light.otf</code></span>.

</div>

---

<div dir="rtl" lang="ar">

## الرخصة

مرخّصة بـ <span dir="ltr">[MPL-2.0](LICENSE)</span> — نسخ ضعيف يسمح بالاستخدام التجاري.

- الاستخدام التجاري مسموح
- تعديلك على ملفات الحزمة يبقى تحت MPL
- تطبيقك يمكن أن يبقى مغلق المصدر

</div>
