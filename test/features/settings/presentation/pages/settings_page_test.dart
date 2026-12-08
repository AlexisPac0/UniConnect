import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/l10n/locale_controller.dart';
import 'package:uniconnect/features/settings/presentation/pages/settings_page.dart';
import 'package:uniconnect/l10n/app_localizations.dart';

import '../../../../helpers/in_memory_locale_preference_store.dart';

void main() {
  late InMemoryLocalePreferenceStore store;
  late LocaleController controller;

  setUp(() {
    store = InMemoryLocalePreferenceStore();
    controller = LocaleController(store);
  });

  tearDown(() => controller.dispose());

  /// Like the real app, the `MaterialApp` follows the controller.
  Future<void> pumpView(WidgetTester tester, {Widget? home}) async {
    await tester.pumpWidget(
      ListenableBuilder(
        listenable: controller,
        builder: (_, _) => MaterialApp(
          locale: controller.preferredLocale ?? const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home ?? SettingsView(localeController: controller),
        ),
      ),
    );
  }

  /// Whether the RadioGroup value matches the option titled [title].
  bool isOptionSelected(WidgetTester tester, String title) {
    final group = tester.widget<RadioGroup<dynamic>>(
      find.byWidgetPredicate((widget) => widget is RadioGroup),
    );
    final option = tester.widget<RadioListTile<dynamic>>(
      find.ancestor(
        of: find.text(title),
        matching: find.byWidgetPredicate((widget) => widget is RadioListTile),
      ),
    );
    return option.value == group.groupValue;
  }

  testWidgets('shows the three language options', (tester) async {
    await pumpView(tester);

    expect(find.widgetWithText(AppBar, 'Settings'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('System default'), findsOneWidget);
    expect(find.text('Hrvatski'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('System default is selected when nothing is saved', (
    tester,
  ) async {
    await pumpView(tester);

    expect(isOptionSelected(tester, 'System default'), isTrue);
    expect(isOptionSelected(tester, 'Hrvatski'), isFalse);
  });

  testWidgets('picking Hrvatski translates the screen and saves it', (
    tester,
  ) async {
    await pumpView(tester);

    await tester.tap(find.text('Hrvatski'));
    await tester.pumpAndSettle();

    expect(controller.preferredLocale, const Locale('hr'));
    expect(store.languageCode, 'hr');
    expect(find.widgetWithText(AppBar, 'Postavke'), findsOneWidget);
    expect(isOptionSelected(tester, 'Hrvatski'), isTrue);
    // Language names stay in their own language.
    expect(find.text('Hrvatski'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('picking System default clears the saved language', (
    tester,
  ) async {
    await controller.setPreferredLocale(const Locale('hr'));
    await pumpView(tester);

    await tester.tap(find.text('Zadano u sustavu'));
    await tester.pumpAndSettle();

    expect(controller.preferredLocale, isNull);
    expect(store.languageCode, isNull);
  });

  testWidgets('SettingsPage gets the controller from get_it', (tester) async {
    getIt.registerSingleton(controller);
    addTearDown(getIt.reset);

    await pumpView(tester, home: const SettingsPage());

    expect(find.byType(SettingsView), findsOneWidget);
  });
}
