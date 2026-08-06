<div dir="rtl" lang="ar">

<p align="center">
  <img src="assets/siglat-logo.svg" alt="سجلات" width="240" />
</p>

<h1 align="center" dir="rtl">سجلات</h1>

<p align="center" dir="rtl">
  <span dir="ltr"><code>flutter_logging_service</code></span> · <strong dir="ltr">siglat</strong><br/>
  سجلّ إنتاجي لتطبيقات Flutter:<br/>
  ملفات على الجهاز، أعطال، جلسات، حماية للبيانات الحساسة، وبثّ مباشر مع عارض مدمج.
</p>

<p align="center" dir="rtl">
  <a href="#لماذا-سجلات">لماذا؟</a> ·
  <a href="#ماذا-تقدّم">ماذا تقدّم؟</a> ·
  <a href="#التثبيت">التثبيت</a> ·
  <a href="#ابدأ-في-دقائق">ابدأ</a> ·
  <a href="#الرخصة">الرخصة</a>
  <br/>
  <a href="README.md" dir="ltr">English</a>
</p>

<p align="center" dir="rtl">
  الاسم من العربية: <strong>سجلات</strong> جمع <em>سَجِلّ</em> — ما يُقيَّد فيه من أحداث.<br/>
  والاسم اللاتيني <strong dir="ltr">siglat</strong> مأخوذ منه.
</p>

<hr />

<h2 dir="rtl" id="لماذا-سجلات">لماذا سجلات؟</h2>

<p dir="rtl">في البداية يكفي <code dir="ltr">print</code>. لاحقًا يظهر الاحتياج الحقيقي:</p>

<ul dir="rtl">
  <li>أثر يبقى بعد إغلاق التطبيق</li>
  <li>ملف مستقل لانهيارات التطبيق</li>
  <li>حماية أرقام الهوية والبريد والمفاتيح قبل أي مشاركة</li>
  <li>تصدير سريع لمرفقات بلاغات الأخطاء</li>
</ul>

<p dir="rtl"><strong>سجلات</strong> تجمع ذلك في حزمة واحدة. الطباعة الملوّنة مدمجة؛ إرسال السجلات لخادم خارجي يبقى قرار تطبيقك. وكتابة الملفات تتم خارج خيط الواجهة حتى لا تتجمّد الشاشة.</p>

<p dir="rtl">الحزمة: <a href="https://github.com/Zyzto/siglat" dir="ltr"><code>flutter_logging_service</code></a></p>

<hr />

<h2 dir="rtl" id="ماذا-تقدّم">ماذا تقدّم؟</h2>

<table dir="rtl">
  <thead>
    <tr><th>المجال</th><th>التفاصيل</th></tr>
  </thead>
  <tbody>
    <tr><td><strong>تخزين</strong></td><td>ملف رئيسي يتدوّر مع الامتلاء، وملف أعطال منفصل، مع حدّ للحجم والعمر</td></tr>
    <tr><td><strong>الطرفية</strong></td><td>ألوان ANSI؛ صامتة في <code dir="ltr">release</code> ما لم تفعّلها</td></tr>
    <tr><td><strong>واجهات الاستخدام</strong></td><td><code dir="ltr">Log</code> السريعة، أو <code dir="ltr">Loggable</code>، أو <code dir="ltr">LoggingService</code> مباشرة</td></tr>
    <tr><td><strong>الجلسة</strong></td><td>معرّف <code dir="ltr">sid</code> على كل سطر دون كسر تنسيق <code dir="ltr">[LEVEL]</code></td></tr>
    <tr><td><strong>الخصوصية</strong></td><td>أقنعة جاهزة اختيارية، وقواعدك عبر <code dir="ltr">MaskingRule</code></td></tr>
    <tr><td><strong>المتابعة اللحظية</strong></td><td><code dir="ltr">stream</code> + عازل حلقّي + ويدجت <code dir="ltr">LogViewer</code></td></tr>
    <tr><td><strong>التصدير</strong></td><td>نص، أرشيف zip، بحث، ونص جاهز لقضية GitHub</td></tr>
    <tr><td><strong>الاستقرار</strong></td><td>كاتب على <code dir="ltr">isolate</code>، طابور، وحدود عند الضغط العالي</td></tr>
  </tbody>
</table>

<p dir="rtl">تعمل كاملًا على Android وiOS وسطح المكتب. على الويب: الطرفية والذاكرة فقط (بدون عازل ملفات على <code dir="ltr">isolate</code>).</p>

<hr />

<h2 dir="rtl" id="التثبيت">التثبيت</h2>

<div dir="ltr">

```yaml
dependencies:
  flutter_logging_service:
    git:
      url: https://github.com/Zyzto/siglat.git
      ref: main   # بعد النشر: ثبّت وسمًا مثل v0.2.0
```

</div>

<div dir="ltr">

```dart
import 'package:flutter_logging_service/flutter_logging_service.dart';
```

</div>

<hr />

<h2 dir="rtl" id="ابدأ-في-دقائق">ابدأ في دقائق</h2>

<p dir="rtl">هيئ الخدمة قبل أي كود آخر يكتب في السجل:</p>

<div dir="ltr">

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

</div>

<p dir="rtl">ثم سجّل كالمعتاد:</p>

<div dir="ltr">

```dart
Log.info('User signed in');
Log.warning('Slow network', error: e, stackTrace: st);
Log.severe('Uncaught failure', error: e, stackTrace: st);

await LoggingService.exportLogsZip();
```

</div>

<hr />

<h2 dir="rtl">ثلاث طرق للكتابة</h2>

<h3 dir="rtl"><code dir="ltr">Log</code> — الأسرع</h3>

<p dir="rtl">في <code dir="ltr">debug</code> / <code dir="ltr">profile</code> يخمّن اسم المكوّن من المكدّس (<code dir="ltr">*Service</code>، <code dir="ltr">*Dao</code>، <code dir="ltr">*Repository</code>). في <code dir="ltr">release</code> لا يُحلَّل المكدّس؛ إن أردت اسمًا ثابتًا استخدم <code dir="ltr">Loggable</code>.</p>

<div dir="ltr">

```dart
Log.debug('cache miss');
Log.info('synced 12 rows');
Log.error('upload failed', error: e, stackTrace: st);
```

</div>

<h3 dir="rtl"><code dir="ltr">Loggable</code> — داخل الصنف</h3>

<p dir="rtl">يأخذ الاسم من <code dir="ltr">runtimeType</code> بتكلفة منخفضة حتى في الإنتاج.</p>

<div dir="ltr">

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

</div>

<h3 dir="rtl"><code dir="ltr">LoggingService</code> — عندما تريد التحكم الكامل</h3>

<div dir="ltr">

```dart
LoggingService.info('route restored', component: 'Nav');
LoggingService.severe(
  'Flutter framework error',
  component: 'CrashHandler',
  error: details.exception,
  stackTrace: details.stack,
);
```

</div>

<h3 dir="rtl">مستويات الخطورة</h3>

<table dir="rtl">
  <thead>
    <tr><th>المستوى</th><th>متى؟</th><th>ملاحظة</th></tr>
  </thead>
  <tbody>
    <tr><td dir="ltr"><code>DEBUG</code></td><td>تفاصيل التطوير</td><td>لا يظهر في <code dir="ltr">release</code> أصلًا</td></tr>
    <tr><td dir="ltr"><code>INFO</code></td><td>مجرى العمل الطبيعي</td><td>الحد الأدنى الافتراضي في <code dir="ltr">release</code></td></tr>
    <tr><td dir="ltr"><code>WARNING</code></td><td>خلل يمكن تجاوزه</td><td></td></tr>
    <tr><td dir="ltr"><code>ERROR</code></td><td>فشل عولج في الكود</td><td>لا يدخل التجميع</td></tr>
    <tr><td dir="ltr"><code>SEVERE</code></td><td>انهيار أو حالة حرجة</td><td>يُنسخ أيضًا لملف الأعطال</td></tr>
  </tbody>
</table>

<hr />

<h2 dir="rtl">الضبط</h2>

<p dir="rtl">يكفي <code dir="ltr">appName</code>؛ الباقي له قيم افتراضية عملية.</p>

<div dir="ltr">

```dart
await LoggingService.init(
  LoggingConfig(
    appName: 'MyApp',
    logFileName: 'myapp.log',
    crashLogFileName: 'myapp_crashes.log',
    logDirectory: null,                    // المجلد الافتراضي: documents/logs
    maxLogFileSize: 5 * 1024 * 1024,
    maxLogFiles: 5,
    maxTotalLogSize: 50 * 1024 * 1024,
    logsRetention: const Duration(days: 14),
    enableAggregation: true,
    aggregationTimeout: const Duration(milliseconds: 100),
    minLogLevel: null,                     // DEBUG أثناء التطوير، INFO في الإنتاج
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

</div>

<table dir="rtl">
  <thead>
    <tr><th>الخيار</th><th>الافتراضي</th><th>الغرض</th></tr>
  </thead>
  <tbody>
    <tr><td dir="ltr"><code>enableConsole</code></td><td dir="ltr"><code>true</code></td><td>الطباعة الملوّنة في الطرفية</td></tr>
    <tr><td dir="ltr"><code>enableConsoleInRelease</code></td><td dir="ltr"><code>false</code></td><td>السماح بالطرفية في الإنتاج (<code dir="ltr">info</code> فأعلى فقط)</td></tr>
    <tr><td dir="ltr"><code>useIsolateWriter</code></td><td dir="ltr"><code>true</code></td><td>إبعاد الكتابة عن خيط الواجهة</td></tr>
    <tr><td dir="ltr"><code>enableDefaultMasking</code></td><td dir="ltr"><code>false</code></td><td>حجب البريد وBearer وJWT وكلمات المرور ومفاتيح API</td></tr>
    <tr><td dir="ltr"><code>startNewSession</code></td><td dir="ltr"><code>true</code></td><td>جلسة جديدة مع كل <code dir="ltr">init</code></td></tr>
  </tbody>
</table>

<hr />

<h2 dir="rtl">الجلسات</h2>

<div dir="ltr">

```dart
final sid = LoggingService.startSession(extra: 'resumed');
```

</div>

<p dir="rtl">شكل السطر ثابت ليبقى التلوين في الأدوات سليمًا:</p>

<div dir="ltr">

```text
[2026-08-06T12:00:00.000Z] [INFO] [MyService] hello sid=s1_abc123
```

</div>

<p dir="rtl">معرّف الجلسة يُلحق في النهاية؛ ولا يمسّ <code dir="ltr">[LEVEL]</code>.</p>

<hr />

<h2 dir="rtl">حماية البيانات الحساسة</h2>

<p dir="rtl">الإخفاء يتم قبل الطرفية والبث والتجميع والملف — لا يصل النص الأصلي لأي مخرج.</p>

<div dir="ltr">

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

</div>

<p dir="rtl">التصدير و<code dir="ltr">formatLogsForGitHub</code> يعتمدان النسخة المحجوبة.</p>

<hr />

<h2 dir="rtl">المتابعة داخل التطبيق</h2>

<div dir="ltr">

```dart
LoggingService.stream.listen((LogRecord r) {
  // r.maskedMessage, r.levelName, r.component, r.sessionId
});

Navigator.of(context).push(
  MaterialPageRoute<void>(builder: (_) => const LogViewer()),
);
```

</div>

<p dir="rtl">التسميات في <code dir="ltr">LogViewer</code> محايدة؛ خصّصها عبر <code dir="ltr">LogViewerLabels</code> إن أردت واجهة عربية كاملة. على الويب أو بدون ملفات يعتمد العارض على الذاكرة الحلقية.</p>

<hr />

<h2 dir="rtl">القراءة والتصدير والبحث</h2>

<div dir="ltr">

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

</div>

<p dir="rtl">دوال القراءة والتصدير والبحث تستدعي <code dir="ltr">flush</code> تلقائيًا. إن فتحت الملفات بنفسك بعد ضغط تسجيل عالٍ، ابدأ بـ <code dir="ltr">flush()</code>.</p>

<hr />

<h2 dir="rtl">الطرفية</h2>

<ul dir="rtl">
  <li>الشكل: <code dir="ltr">[appName] [LEVEL] message</code></li>
  <li>الألوان: رمادي / أخضر / <strong>أزرق للتحذير</strong> / أحمر</li>
  <li>في التطوير: تعمل مع <code dir="ltr">enableConsole</code></li>
  <li>في الإنتاج: صامتة إلا مع <code dir="ltr">enableConsoleInRelease</code></li>
  <li>حتى مع تفعيل الطرفية في الإنتاج، <code dir="ltr">DEBUG</code> يبقى محجوبًا</li>
  <li>في الملف يُكتب <code dir="ltr">SEVERE</code> كما هو؛ وفي الطرفية يظهر كـ <code dir="ltr">ERROR</code> للتوافق مع السلوك السابق</li>
</ul>

<p dir="rtl">لا حاجة لحزمة طباعة خارجية.</p>

<hr />

<h2 dir="rtl">دمج الرسائل المتكررة</h2>

<p dir="rtl">إن تكرّر نفس النداء <code dir="ltr">method(params)</code> من نفس المكوّن والمستوى، يُلخَّص في <strong>الملف</strong>. الرسائل المختلفة تُطبع فورًا. ومستويا <code dir="ltr">error</code> و<code dir="ltr">severe</code> لا يُدمجان.</p>

<div dir="ltr">

```text
[INFO] [AGGREGATED] fetch() called 12 times (id: 1, 2, 3 …)
```

</div>

<hr />

<h2 dir="rtl">الكتابة خارج خيط الواجهة</h2>

<p dir="rtl">مع <code dir="ltr">useIsolateWriter</code> (مفعّل افتراضيًا على منصات الملفات)، تجري الكتابة والتدوير والأرشفة على <code dir="ltr">isolate</code> مستقل.</p>

<p dir="rtl">إذا امتلأ الطابور:</p>

<ul dir="rtl">
  <li>يُسمح بإسقاط <code dir="ltr">debug</code> و<code dir="ltr">info</code></li>
  <li>لا يُسقَط <code dir="ltr">error</code> ولا <code dir="ltr">severe</code></li>
</ul>

<p dir="rtl">ويمكن تقييد المعدّل اختياريًا بـ <code dir="ltr">perLevelQuotas</code> و<code dir="ltr">quotaWindow</code>.</p>

<hr />

<h2 dir="rtl">الإيقاف وإعادة التشغيل</h2>

<div dir="ltr">

```dart
LoggingService.setMinLogLevel(LogLevel.warning);
LoggingService.setAggregationEnabled(false);

await LoggingService.flush();
await LoggingService.dispose();
```

</div>

<p dir="rtl">بعد <code dir="ltr">dispose</code> يمكنك استدعاء <code dir="ltr">init</code> من جديد.</p>

<hr />

<h2 dir="rtl">في الاختبارات</h2>

<div dir="ltr">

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

</div>

<p dir="rtl">أو عطّل الملفات بـ <code dir="ltr">disableFileLogging()</code>. للاختبارات الحتمية فضّل <code dir="ltr">MemoryLogFileStore</code>.</p>

<hr />

<h2 dir="rtl">جرّب المثال</h2>

<div dir="ltr">

```bash
cd example
flutter pub get
flutter run
```

</div>

<p dir="rtl">يشمل الجلسات، الإخفاء، تصدير zip، وعارض السجلّ الحي.</p>

<hr />

<h2 dir="rtl" id="الرخصة">الرخصة</h2>

<p dir="rtl">مرخّصة بـ <a href="LICENSE" dir="ltr">MPL-2.0</a>.</p>

<ul dir="rtl">
  <li>الاستخدام التجاري مسموح.</li>
  <li>تعديلك على ملفات الحزمة يبقى تحت MPL.</li>
  <li>تطبيقك نفسه يمكن أن يبقى مغلق المصدر؛ لا يلزمك نشر كود التطبيق لمجرد أنك تستخدم سجلات.</li>
</ul>

</div>
