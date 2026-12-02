import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks the translation files against the English template, so that a
/// string added to one language only is caught by CI.
void main() {
  Map<String, Object?> readArb(String locale) {
    final file = File('lib/l10n/app_$locale.arb');
    return (jsonDecode(file.readAsStringSync()) as Map).cast<String, Object?>();
  }

  /// Message keys, without the `@key` metadata and `@@locale`.
  Map<String, String> messages(Map<String, Object?> arb) {
    return {
      for (final MapEntry(:key, :value) in arb.entries)
        if (!key.startsWith('@')) key: value! as String,
    };
  }

  /// Placeholder names used in [message], e.g. `{code}`; ICU plural and
  /// select names (`{count, plural, ...}`) included.
  Set<String> placeholdersOf(String message) {
    return RegExp(
      r'\{(\w+)[,}]',
    ).allMatches(message).map((match) => match.group(1)!).toSet();
  }

  final template = readArb('en');
  final english = messages(template);
  const translations = ['hr'];

  test('the template documents every message', () {
    for (final key in english.keys) {
      expect(template['@$key'], isA<Map<String, Object?>>(), reason: key);
    }
  });

  for (final locale in translations) {
    group(locale, () {
      final arb = readArb(locale);
      final translated = messages(arb);

      test('declares its locale', () {
        expect(arb['@@locale'], locale);
      });

      test('has exactly the keys of the English template', () {
        final keys = translated.keys.toSet();
        expect(
          english.keys.toSet().difference(keys),
          isEmpty,
          reason: 'missing in app_$locale.arb',
        );
        expect(
          keys.difference(english.keys.toSet()),
          isEmpty,
          reason: 'unknown in app_$locale.arb (not in app_en.arb)',
        );
      });

      test('has no empty message', () {
        for (final MapEntry(:key, :value) in translated.entries) {
          expect(value.trim(), isNotEmpty, reason: key);
        }
      });

      test('uses only the placeholders of the template', () {
        for (final MapEntry(:key, :value) in translated.entries) {
          final allowed = placeholdersOf(english[key]!);
          final declared = switch (template['@$key']) {
            {'placeholders': final Map<String, Object?> placeholders} =>
              placeholders.keys,
            _ => const <String>[],
          };
          expect(
            placeholdersOf(value).difference({...allowed, ...declared}),
            isEmpty,
            reason: key,
          );
        }
      });

      if (locale == 'hr') {
        test('Croatian plurals have the one, few and other forms', () {
          for (final MapEntry(:key, :value) in translated.entries) {
            if (!value.contains(', plural,')) continue;
            for (final form in ['one{', 'few{', 'other{']) {
              expect(value, contains(form), reason: '$key needs $form');
            }
          }
        });
      }
    });
  }
}
