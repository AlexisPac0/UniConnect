import 'dart:ui';

import 'package:uniconnect/l10n/app_localizations.dart';

/// Locale used when neither the user's choice nor the device language is
/// supported.
const Locale fallbackLocale = Locale('en');

/// Whether the app has translations for the language of [locale].
bool isSupportedLanguage(Locale locale) {
  return AppLocalizations.supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );
}

/// Decides the language of the app, in this order:
///
/// 1. [preferred], the language the user picked in the settings;
/// 2. the first of [deviceLocales] (the device languages, by order of
///    preference) whose language is translated;
/// 3. [fallbackLocale].
///
/// Only the language code is kept: `hr_HR` resolves to `hr`.
Locale resolveAppLocale({Locale? preferred, List<Locale>? deviceLocales}) {
  final candidates = [?preferred, ...?deviceLocales];
  for (final locale in candidates) {
    if (isSupportedLanguage(locale)) return Locale(locale.languageCode);
  }
  return fallbackLocale;
}
