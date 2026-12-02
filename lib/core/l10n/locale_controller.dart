import 'package:flutter/widgets.dart';
import 'package:uniconnect/core/l10n/locale_preference_store.dart';
import 'package:uniconnect/core/l10n/locale_resolution.dart';

/// Holds the language picked by the user and notifies its listeners (the
/// `MaterialApp`) when it changes, so the whole app switches language at
/// once, without a restart.
///
/// [preferredLocale] is `null` while the app follows the device language;
/// `MaterialApp` then resolves it with [resolveAppLocale].
class LocaleController extends ChangeNotifier {
  LocaleController(this._store);

  final LocalePreferenceStore _store;

  Locale? _preferredLocale;

  /// The language picked by the user, or `null` to follow the device.
  Locale? get preferredLocale => _preferredLocale;

  /// Reads the saved language. Call it once before `runApp` so the first
  /// frame is already in the right language.
  ///
  /// A missing, unsupported or unreadable value means: follow the device.
  Future<void> load() async {
    String? code;
    try {
      code = await _store.read();
    } catch (error) {
      debugPrint('Could not read the saved language: $error');
    }
    final locale = code == null ? null : Locale(code);
    _update(locale != null && isSupportedLanguage(locale) ? locale : null);
  }

  /// Switches the app to [locale] and saves it; `null` goes back to the
  /// device language and clears the saved choice.
  ///
  /// If saving fails, the language still changes until the app is closed.
  Future<void> setPreferredLocale(Locale? locale) async {
    if (locale != null && !isSupportedLanguage(locale)) {
      throw ArgumentError.value(locale, 'locale', 'Unsupported language');
    }
    final normalized = locale == null ? null : Locale(locale.languageCode);
    if (normalized == _preferredLocale) return;
    _update(normalized);
    try {
      await _store.write(normalized?.languageCode);
    } catch (error) {
      debugPrint('Could not save the language: $error');
    }
  }

  void _update(Locale? locale) {
    if (locale == _preferredLocale) return;
    _preferredLocale = locale;
    notifyListeners();
  }
}
