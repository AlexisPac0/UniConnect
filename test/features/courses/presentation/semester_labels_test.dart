import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/features/courses/presentation/semester_labels.dart';
import 'package:uniconnect/l10n/app_localizations.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final hr = lookupAppLocalizations(const Locale('hr'));

  test('English names the season and its year', () {
    expect(en.semesterLabel('2026-FALL'), 'Fall 2026');
    expect(en.semesterLabel('2026-SPRING'), 'Spring 2026');
  });

  test('Croatian names the semester and its academic year', () {
    // Fall 2026 is the winter semester of 2026/2027; spring 2026 the summer
    // semester of 2025/2026.
    expect(hr.semesterLabel('2026-FALL'), 'Zimski semestar 2026./2027.');
    expect(hr.semesterLabel('2026-SPRING'), 'Ljetni semestar 2025./2026.');
  });

  test('a value in another format is shown as is', () {
    expect(en.semesterLabel('Fall 2023'), 'Fall 2023');
    expect(hr.semesterLabel('2026-WINTER'), '2026-WINTER');
  });
}
