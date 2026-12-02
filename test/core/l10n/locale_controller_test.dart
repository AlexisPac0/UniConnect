import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/core/l10n/locale_controller.dart';
import 'package:uniconnect/core/l10n/locale_preference_store.dart';

import '../../helpers/in_memory_locale_preference_store.dart';

class FailingLocalePreferenceStore implements LocalePreferenceStore {
  @override
  Future<String?> read() => throw Exception('storage unavailable');

  @override
  Future<void> write(String? languageCode) {
    throw Exception('storage unavailable');
  }
}

void main() {
  late InMemoryLocalePreferenceStore store;
  late LocaleController controller;
  late int notifications;

  setUp(() {
    store = InMemoryLocalePreferenceStore();
    controller = LocaleController(store);
    notifications = 0;
    controller.addListener(() => notifications++);
  });

  tearDown(() => controller.dispose());

  group('load', () {
    test('follows the device when nothing is saved', () async {
      await controller.load();

      expect(controller.preferredLocale, isNull);
      expect(notifications, 0);
    });

    test('restores the saved language', () async {
      store.languageCode = 'hr';

      await controller.load();

      expect(controller.preferredLocale, const Locale('hr'));
      expect(notifications, 1);
    });

    test('ignores a saved language that is not supported', () async {
      store.languageCode = 'fr';

      await controller.load();

      expect(controller.preferredLocale, isNull);
    });

    test('follows the device when the storage cannot be read', () async {
      final failing = LocaleController(FailingLocalePreferenceStore());
      addTearDown(failing.dispose);

      await failing.load();

      expect(failing.preferredLocale, isNull);
    });
  });

  group('setPreferredLocale', () {
    test('switches the language at once and saves it', () async {
      await controller.setPreferredLocale(const Locale('hr'));

      expect(controller.preferredLocale, const Locale('hr'));
      expect(notifications, 1);
      expect(store.languageCode, 'hr');
    });

    test('keeps only the language code', () async {
      await controller.setPreferredLocale(const Locale('en', 'GB'));

      expect(controller.preferredLocale, const Locale('en'));
      expect(store.languageCode, 'en');
    });

    test(
      'null goes back to the device language and clears the choice',
      () async {
        store.languageCode = 'hr';
        await controller.load();

        await controller.setPreferredLocale(null);

        expect(controller.preferredLocale, isNull);
        expect(store.languageCode, isNull);
      },
    );

    test('does nothing when the language does not change', () async {
      await controller.setPreferredLocale(const Locale('hr'));

      await controller.setPreferredLocale(const Locale('hr'));

      expect(notifications, 1);
      expect(store.writes, 1);
    });

    test('rejects an unsupported language', () async {
      await expectLater(
        controller.setPreferredLocale(const Locale('fr')),
        throwsArgumentError,
      );
      expect(controller.preferredLocale, isNull);
      expect(store.writes, 0);
    });

    test('still switches when the language cannot be saved', () async {
      final failing = LocaleController(FailingLocalePreferenceStore());
      addTearDown(failing.dispose);

      await failing.setPreferredLocale(const Locale('hr'));

      expect(failing.preferredLocale, const Locale('hr'));
    });
  });

  test('the choice survives a restart of the app', () async {
    await controller.setPreferredLocale(const Locale('hr'));

    // A new controller reading the same storage, as on the next launch.
    final afterRestart = LocaleController(store);
    addTearDown(afterRestart.dispose);
    await afterRestart.load();

    expect(afterRestart.preferredLocale, const Locale('hr'));
  });

  test('System default survives a restart of the app', () async {
    await controller.setPreferredLocale(const Locale('hr'));
    await controller.setPreferredLocale(null);

    final afterRestart = LocaleController(store);
    addTearDown(afterRestart.dispose);
    await afterRestart.load();

    expect(afterRestart.preferredLocale, isNull);
  });
}
