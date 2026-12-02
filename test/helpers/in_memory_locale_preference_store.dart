import 'package:uniconnect/core/l10n/locale_preference_store.dart';

/// [LocalePreferenceStore] kept in memory, standing for shared_preferences.
///
/// Share one instance between two `LocaleController`s to simulate a restart
/// of the app.
class InMemoryLocalePreferenceStore implements LocalePreferenceStore {
  InMemoryLocalePreferenceStore([this.languageCode]);

  /// The saved language code, `null` when nothing is saved.
  String? languageCode;

  int writes = 0;

  @override
  Future<String?> read() async => languageCode;

  @override
  Future<void> write(String? languageCode) async {
    writes++;
    this.languageCode = languageCode;
  }
}
