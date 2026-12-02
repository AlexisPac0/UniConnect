import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uniconnect/core/l10n/locale_preference_store.dart';

class MockSharedPreferencesAsync extends Mock
    implements SharedPreferencesAsync {}

void main() {
  const key = SharedPreferencesLocalePreferenceStore.key;

  late MockSharedPreferencesAsync preferences;
  late SharedPreferencesLocalePreferenceStore store;

  setUp(() {
    preferences = MockSharedPreferencesAsync();
    store = SharedPreferencesLocalePreferenceStore(preferences);
  });

  test('reads the saved language code', () async {
    when(() => preferences.getString(key)).thenAnswer((_) async => 'hr');

    expect(await store.read(), 'hr');
  });

  test('reads null when nothing is saved', () async {
    when(() => preferences.getString(key)).thenAnswer((_) async => null);

    expect(await store.read(), isNull);
  });

  test('saves a language code', () async {
    when(() => preferences.setString(key, 'en')).thenAnswer((_) async {});

    await store.write('en');

    verify(() => preferences.setString(key, 'en')).called(1);
  });

  test('null removes the saved language', () async {
    when(() => preferences.remove(key)).thenAnswer((_) async {});

    await store.write(null);

    verify(() => preferences.remove(key)).called(1);
    verifyNever(() => preferences.setString(any(), any()));
  });
}
