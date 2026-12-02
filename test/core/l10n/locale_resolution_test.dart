import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/core/l10n/locale_resolution.dart';

void main() {
  group('resolveAppLocale', () {
    test('1. the language saved by the user wins', () {
      expect(
        resolveAppLocale(
          preferred: const Locale('hr'),
          deviceLocales: const [Locale('en', 'US')],
        ),
        const Locale('hr'),
      );
      expect(
        resolveAppLocale(
          preferred: const Locale('en'),
          deviceLocales: const [Locale('hr', 'HR')],
        ),
        const Locale('en'),
      );
    });

    test('2. without a saved language, a Croatian device gives hr', () {
      expect(
        resolveAppLocale(deviceLocales: const [Locale('hr', 'HR')]),
        const Locale('hr'),
      );
    });

    test('2. an English device gives en, whatever its country', () {
      expect(
        resolveAppLocale(deviceLocales: const [Locale('en', 'GB')]),
        const Locale('en'),
      );
    });

    test('2. the first translated device language is used', () {
      expect(
        resolveAppLocale(
          deviceLocales: const [Locale('de', 'DE'), Locale('hr', 'HR')],
        ),
        const Locale('hr'),
      );
    });

    test('3. falls back to English for other device languages', () {
      expect(
        resolveAppLocale(
          deviceLocales: const [Locale('de', 'DE'), Locale('fr')],
        ),
        fallbackLocale,
      );
      expect(fallbackLocale, const Locale('en'));
    });

    test('3. falls back to English without any information', () {
      expect(resolveAppLocale(), fallbackLocale);
      expect(resolveAppLocale(deviceLocales: const []), fallbackLocale);
    });

    test('an unsupported saved language is ignored', () {
      expect(
        resolveAppLocale(
          preferred: const Locale('fr'),
          deviceLocales: const [Locale('hr')],
        ),
        const Locale('hr'),
      );
    });
  });

  test('isSupportedLanguage looks at the language code only', () {
    expect(isSupportedLanguage(const Locale('hr', 'BA')), isTrue);
    expect(isSupportedLanguage(const Locale('en', 'US')), isTrue);
    expect(isSupportedLanguage(const Locale('sr')), isFalse);
  });
}
