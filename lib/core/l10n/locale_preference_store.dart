import 'package:shared_preferences/shared_preferences.dart';

/// Where the language picked by the user is saved between launches.
abstract interface class LocalePreferenceStore {
  /// The saved language code (`hr`, `en`), or `null` to follow the device.
  Future<String?> read();

  /// Saves [languageCode], or clears the saved language when `null`.
  Future<void> write(String? languageCode);
}

/// [LocalePreferenceStore] backed by shared_preferences.
class SharedPreferencesLocalePreferenceStore implements LocalePreferenceStore {
  SharedPreferencesLocalePreferenceStore(this._preferences);

  /// Key of the saved language code.
  static const String key = 'settings.languageCode';

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> read() => _preferences.getString(key);

  @override
  Future<void> write(String? languageCode) {
    return languageCode == null
        ? _preferences.remove(key)
        : _preferences.setString(key, languageCode);
  }
}
