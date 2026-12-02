import 'package:flutter/material.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/l10n/locale_controller.dart';
import 'package:uniconnect/core/theme/theme.dart';

/// Settings screen. Reads the app-wide [LocaleController] from get_it.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsView(localeController: getIt<LocaleController>());
  }
}

/// UI of the settings screen; takes its [LocaleController] as a parameter,
/// which makes it easy to test with a fake store.
class SettingsView extends StatelessWidget {
  const SettingsView({super.key, required this.localeController});

  final LocaleController localeController;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListenableBuilder(
        listenable: localeController,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          children: [
            _SectionHeader(l10n.settingsLanguageTitle),
            RadioGroup<_LanguageOption>(
              groupValue: _LanguageOption.of(localeController.preferredLocale),
              onChanged: (option) {
                if (option == null) return;
                localeController.setPreferredLocale(option.locale);
              },
              child: Column(
                children: [
                  RadioListTile(
                    value: _LanguageOption.system,
                    title: Text(l10n.settingsLanguageSystem),
                    subtitle: Text(l10n.settingsLanguageSystemSubtitle),
                  ),
                  // Each language is named in its own language, so that it
                  // can be found whatever the current language is.
                  RadioListTile(
                    value: _LanguageOption.croatian,
                    title: Text(l10n.languageNameCroatian),
                  ),
                  RadioListTile(
                    value: _LanguageOption.english,
                    title: Text(l10n.languageNameEnglish),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The choices of the language section; [system] follows the device.
enum _LanguageOption {
  system(null),
  croatian(Locale('hr')),
  english(Locale('en'));

  const _LanguageOption(this.locale);

  final Locale? locale;

  static _LanguageOption of(Locale? locale) {
    return values.firstWhere(
      (option) => option.locale?.languageCode == locale?.languageCode,
      orElse: () => system,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: context.textStyles.titleSmall?.copyWith(
            color: context.colors.primary,
          ),
        ),
      ),
    );
  }
}
