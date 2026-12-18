import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uniconnect/features/timetable/data/datasources/timetable_sync_store.dart';

import '../../fixtures.dart';

void main() {
  const store = SharedPreferencesTimetableSyncStore();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('reads null before the first synchronisation', () async {
    expect(await store.read(tStudentId), isNull);
  });

  test('reads back the saved date', () async {
    await store.write(tStudentId, tNow);

    expect(await store.read(tStudentId), tNow);
  });

  test('keeps only the last date', () async {
    final later = tNow.add(const Duration(hours: 2));

    await store.write(tStudentId, tNow);
    await store.write(tStudentId, later);

    expect(await store.read(tStudentId), later);
  });

  test('each student has their own date', () async {
    await store.write(tStudentId, tNow);

    expect(await store.read('student-2'), isNull);
  });
}
