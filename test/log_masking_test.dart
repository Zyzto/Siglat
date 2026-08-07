import 'package:flutter_logging_service/flutter_logging_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MaskingRule / LogMasker', () {
    test('literal and regex rules apply', () {
      final masker = LogMasker()
        ..addRule(MaskingRule('SECRET', replacement: '***'))
        ..addRule(
          MaskingRule(r'\d{3}', isRegExp: true, replacement: '###'),
        );

      expect(masker.mask('SECRET and 123'), '*** and ###');
    });

    test('defaultRules redact email, bearer, jwt, password, api key', () {
      final masker = LogMasker()..addRules(LogMasker.defaultRules());
      final out = masker.mask(
        'user a@b.co '
        'Authorization: Bearer abc.def_ghi '
        'jwt=eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIn0.signature '
        'password=hunter2 '
        'api_key=sk-12345',
      );

      expect(out, contains('[EMAIL]'));
      expect(out, isNot(contains('a@b.co')));
      expect(out, contains('Bearer [TOKEN]'));
      expect(out, isNot(contains('abc.def_ghi')));
      expect(out, contains('[JWT]'));
      expect(out, contains('password=[REDACTED]'));
      expect(out, isNot(contains('hunter2')));
      expect(out, contains('secret=[REDACTED]'));
      expect(out, isNot(contains('sk-12345')));
    });

    test('clear removes rules', () {
      final masker = LogMasker()
        ..addRule(MaskingRule('x', replacement: 'y'))
        ..clear();
      expect(masker.rules, isEmpty);
      expect(masker.mask('x'), 'x');
    });
  });

  group('LoggingService masking', () {
    tearDown(() async {
      await LoggingService.dispose();
    });

    test('enableDefaultMasking + clearMaskingRules', () async {
      await LoggingService.init(
        const LoggingConfig(
          appName: 'MaskP1',
          enableAggregation: false,
          startNewSession: false,
          enableConsole: false,
          enableDefaultMasking: true,
        ),
        store: MemoryLogFileStore(),
      );

      LoggingService.info('mail=test@example.com');
      await LoggingService.flush();
      expect(
        LoggingService.bufferedRecords.last.maskedMessage,
        contains('[EMAIL]'),
      );

      LoggingService.clearMaskingRules();
      LoggingService.info('mail=other@example.com');
      await LoggingService.flush();
      expect(
        LoggingService.bufferedRecords.last.maskedMessage,
        contains('other@example.com'),
      );
    });

    test('error object is masked in record', () async {
      await LoggingService.init(
        const LoggingConfig(
          appName: 'MaskErr',
          enableAggregation: false,
          startNewSession: false,
          enableConsole: false,
          enableDefaultMasking: true,
        ),
        store: MemoryLogFileStore(),
      );

      LoggingService.error('failed', error: Exception('password=leak'));
      await LoggingService.flush();
      final err = LoggingService.bufferedRecords
          .where((r) => r.message == 'failed')
          .last
          .error
          ?.toString();
      expect(err, isNotNull);
      expect(err!, contains('password=[REDACTED]'));
      expect(err, isNot(contains('leak')));
    });
  });
}
