<div dir="rtl" lang="ar">

<p align="center">
  <img src="assets/siglat-logo.svg" alt="سجلات" width="220" />
</p>

<h1 align="center">سجلات</h1>

<p align="center">
  <span dir="ltr"><code>flutter_logging_service</code></span> · <span dir="ltr"><strong>siglat</strong></span><br/>
  سجلّ إنتاجي لتطبيقات Flutter:<br/>
  ملفات على الجهاز، أعطال، جلسات، حماية للبيانات الحساسة، وبثّ مباشر مع عارض مدمج.
</p>

<p align="center">
  <a href="#لماذا-سجلات">لماذا؟</a> ·
  <a href="#ماذا-تقدّم">ماذا تقدّم؟</a> ·
  <a href="#التثبيت">التثبيت</a> ·
  <a href="#ابدأ-في-دقائق">ابدأ</a> ·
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

## لماذا سجلات؟

في البداية يكفي <span dir="ltr">`print`</span>. لاحقًا يظهر الاحتياج الحقيقي:

- أثر يبقى بعد إغلاق التطبيق
- ملف مستقل لانهيارات التطبيق
- حماية أرقام الهوية والبريد والمفاتيح قبل أي مشاركة
- تصدير سريع لمرفقات بلاغات الأخطاء

**سجلات** تجمع ذلك في حزمة واحدة. الطباعة الملوّنة مدمجة؛ إرسال السجلات لخادم خارجي يبقى قرار تطبيقك. وكتابة الملفات تتم خارج خيط الواجهة حتى لا تتجمّد الشاشة.

الحزمة: <span dir="ltr">[`flutter_logging_service`](https://github.com/Zyzto/Siglat)</span>

</div>

---

<div dir="rtl" lang="ar">

## ماذا تقدّم؟

| المجال | التفاصيل |
| --- | --- |
| **تخزين** | ملف رئيسي يتدوّر مع الامتلاء، وملف أعطال منفصل، مع حدّ للحجم والعمر |
| **الطرفية** | ألوان ANSI؛ صامتة في <span dir="ltr">`release`</span> ما لم تفعّلها |
| **واجهات الاستخدام** | <span dir="ltr">`Log`</span> أو <span dir="ltr">`Loggable`</span> أو <span dir="ltr">`LoggingService`</span> |
| **الجلسة** | معرّف <span dir="ltr">`sid`</span> دون كسر تنسيق <span dir="ltr">`[LEVEL]`</span> |
| **الخصوصية** | أقنعة جاهزة اختيارية، وقواعد عبر <span dir="ltr">`MaskingRule`</span> |
| **المتابعة اللحظية** | <span dir="ltr">`stream`</span> + عازل حلقّي + <span dir="ltr">`LogViewer`</span> |
| **التصدير** | نص، zip، بحث، ونص جاهز لقضية GitHub |
| **الاستقرار** | كاتب على <span dir="ltr">`isolate`</span>، طابور، وحدود عند الضغط العالي |

تعمل كاملًا على Android وiOS وسطح المكتب. على الويب: الطرفية والذاكرة فقط.

</div>

---

<div dir="rtl" lang="ar">

## التثبيت

</div>

```yaml
dependencies:
  flutter_logging_service:
    git:
      url: https://github.com/Zyzto/Siglat.git
      ref: main   # بعد النشر: ثبّت وسمًا مثل v0.2.0
```

```dart
import 'package:flutter_logging_service/flutter_logging_service.dart';
```

---

<div dir="rtl" lang="ar">

## ابدأ في دقائق

هيئ الخدمة قبل أي كود آخر يكتب في السجل:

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

ثم سجّل كالمعتاد:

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

في <span dir="ltr">`debug`</span> / <span dir="ltr">`profile`</span> يخمّن اسم المكوّن من المكدّس. في <span dir="ltr">`release`</span> لا يُحلَّل المكدّس؛ إن أردت اسمًا ثابتًا استخدم <span dir="ltr">`Loggable`</span>.

</div>

```dart
Log.debug('cache miss');
Log.info('synced 12 rows');
Log.error('upload failed', error: e, stackTrace: st);
```

<div dir="rtl" lang="ar">

### داخل الصنف: Loggable

يأخذ الاسم من <span dir="ltr">`runtimeType`</span> بتكلفة منخفضة حتى في الإنتاج.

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

### التحكم الكامل: LoggingService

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
| <span dir="ltr">`ERROR`</span> | فشل عولج في الكود | لا يدخل التجميع |
| <span dir="ltr">`SEVERE`</span> | انهيار أو حالة حرجة | يُنسخ أيضًا لملف الأعطال |

</div>

---

<div dir="rtl" lang="ar">

## الضبط

يكفي <span dir="ltr">`appName`</span>؛ الباقي له قيم افتراضية عملية.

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
| <span dir="ltr">`enableConsole`</span> | <span dir="ltr">`true`</span> | الطباعة الملوّنة |
| <span dir="ltr">`enableConsoleInRelease`</span> | <span dir="ltr">`false`</span> | الطرفية في الإنتاج |
| <span dir="ltr">`useIsolateWriter`</span> | <span dir="ltr">`true`</span> | إبعاد الكتابة عن خيط الواجهة |
| <span dir="ltr">`enableDefaultMasking`</span> | <span dir="ltr">`false`</span> | حجب البيانات الحساسة الشائعة |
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

شكل السطر ثابت ليبقى التلوين في الأدوات سليمًا:

</div>

```text
[2026-08-06T12:00:00.000Z] [INFO] [MyService] hello sid=s1_abc123
```

<div dir="rtl" lang="ar">

معرّف الجلسة يُلحق في النهاية؛ ولا يمسّ <span dir="ltr">`[LEVEL]`</span>.

</div>

---

<div dir="rtl" lang="ar">

## حماية البيانات الحساسة

الإخفاء يتم قبل الطرفية والبث والتجميع والملف.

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

خصّص التسميات عبر <span dir="ltr">`LogViewerLabels`</span> إن أردت واجهة عربية. على الويب يعتمد العارض على الذاكرة الحلقية.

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

دوال القراءة والتصدير تستدعي <span dir="ltr">`flush`</span> تلقائيًا.

</div>

---

<div dir="rtl" lang="ar">

## الطرفية

- الشكل: <span dir="ltr">`[appName] [LEVEL] message`</span>
- الألوان: رمادي / أخضر / **أزرق للتحذير** / أحمر
- في التطوير: مع <span dir="ltr">`enableConsole`</span>
- في الإنتاج: صامتة إلا مع <span dir="ltr">`enableConsoleInRelease`</span>
- <span dir="ltr">`DEBUG`</span> يبقى محجوبًا في الإنتاج حتى مع الطرفية
- <span dir="ltr">`SEVERE`</span> في الملف كما هو، وفي الطرفية كـ <span dir="ltr">`ERROR`</span>

لا حاجة لحزمة طباعة خارجية.

</div>

---

<div dir="rtl" lang="ar">

## دمج الرسائل المتكررة

إن تكرّر نفس النداء من نفس المكوّن والمستوى، يُلخَّص في **الملف**. رسائل <span dir="ltr">`error`</span> و<span dir="ltr">`severe`</span> لا تُدمَج.

</div>

```text
[INFO] [AGGREGATED] fetch() called 12 times (id: 1, 2, 3 …)
```

---

<div dir="rtl" lang="ar">

## الكتابة خارج خيط الواجهة

مع <span dir="ltr">`useIsolateWriter`</span> تجري الكتابة على <span dir="ltr">`isolate`</span> مستقل.

إذا امتلأ الطابور:

- قد تُسقَط <span dir="ltr">`debug`</span> و<span dir="ltr">`info`</span>
- لا تُسقَط <span dir="ltr">`error`</span> ولا <span dir="ltr">`severe`</span>

</div>

---

<div dir="rtl" lang="ar">

## الإيقاف وإعادة التشغيل

</div>

```dart
LoggingService.setMinLogLevel(LogLevel.warning);
LoggingService.setAggregationEnabled(false);

await LoggingService.flush();
await LoggingService.dispose();
```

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

فضّل <span dir="ltr">`MemoryLogFileStore`</span> للاختبارات الحتمية.

</div>

---

<div dir="rtl" lang="ar">

## جرّب المثال

</div>

```bash
cd example
flutter pub get
flutter run
```

---

<div dir="rtl" lang="ar">

## الرخصة

مرخّصة بـ <span dir="ltr">[MPL-2.0](LICENSE)</span>.

- الاستخدام التجاري مسموح
- تعديلك على ملفات الحزمة يبقى تحت MPL
- تطبيقك يمكن أن يبقى مغلق المصدر

</div>
