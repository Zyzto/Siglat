import 'package:flutter_logging_service/flutter_logging_service.dart';
import 'package:flutter_test/flutter_test.dart';

class PreferencesService {
  void logTheme() => Log.info('theme loaded');
}

class HabitDao {
  void logFetch() => Log.info('dao fetch');
}

class HabitRepository {
  void logSync() => Log.warning('repo sync');
}

class PlainHelper {
  void logPlain() => Log.info('no component');
}

class OrderService {
  void logAllLevels() {
    Log.debug('d');
    Log.info('i');
    Log.warning('w');
    Log.error('e');
    Log.severe('s');
  }
}

class HabitDaoGeneric<T> with Loggable {
  void run() {
    logInfo('generic dao');
    logWarning('generic warn');
    logError('generic err');
  }
}

class WidgetController with Loggable {
  void run() {
    logDebug('ctrl debug');
    logInfo('ctrl info');
    logSevere('ctrl severe');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    await LoggingService.dispose();
  });

  Future<void> initMemory() async {
    LoggingService.disableFileLogging();
    await LoggingService.init(
      const LoggingConfig(
        appName: 'HelperApp',
        enableAggregation: false,
        startNewSession: false,
        enableConsole: false,
      ),
      store: MemoryLogFileStore(),
    );
  }

  group('Log helper', () {
    test('detects Service / Dao / Repository component from stack', () async {
      await initMemory();

      PreferencesService().logTheme();
      HabitDao().logFetch();
      HabitRepository().logSync();
      PlainHelper().logPlain();
      await LoggingService.flush();

      final byMsg = {
        for (final r in LoggingService.bufferedRecords) r.message: r,
      };

      expect(byMsg['theme loaded']?.component, 'PreferencesService');
      expect(byMsg['dao fetch']?.component, 'HabitDao');
      expect(byMsg['repo sync']?.component, 'HabitRepository');
      expect(byMsg['no component']?.component, isNull);
    });

    test('forwards all levels to LoggingService', () async {
      await initMemory();
      OrderService().logAllLevels();
      await LoggingService.flush();

      final levels = LoggingService.bufferedRecords
          .where((r) => ['d', 'i', 'w', 'e', 's'].contains(r.message))
          .map((r) => r.levelName)
          .toList();

      expect(
        levels,
        containsAll(['DEBUG', 'INFO', 'WARNING', 'ERROR', 'SEVERE']),
      );
      expect(
        LoggingService.bufferedRecords
            .where((r) => r.message == 'd')
            .single
            .component,
        'OrderService',
      );
    });
  });

  group('Loggable mixin', () {
    test('uses runtimeType without generics as component', () async {
      await initMemory();
      HabitDaoGeneric<String>().run();
      await LoggingService.flush();

      final records = LoggingService.bufferedRecords
          .where((r) => r.message.startsWith('generic'))
          .toList();
      expect(records, isNotEmpty);
      for (final r in records) {
        expect(r.component, 'HabitDaoGeneric');
        expect(r.component, isNot(contains('<')));
      }
    });

    test('forwards log* methods', () async {
      await initMemory();
      WidgetController().run();
      await LoggingService.flush();

      final msgs = LoggingService.bufferedRecords
          .where((r) => r.message.startsWith('ctrl'))
          .map((r) => r.levelName)
          .toSet();
      expect(msgs, containsAll(['DEBUG', 'INFO', 'SEVERE']));
      expect(
        LoggingService.bufferedRecords
            .where((r) => r.message == 'ctrl info')
            .single
            .component,
        'WidgetController',
      );
    });
  });
}
