import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:uniconnect/features/timetable/data/datasources/timetable_sync_store.dart';
import 'package:uniconnect/features/timetable/domain/entities/date_range.dart';

import '../../fixtures.dart';

void main() {
  late SharedPreferencesAsync preferences;
  late SharedPreferencesTimetableSyncStore store;

  final thursday = DateRange.day(DateTime(2026, 12, 3));

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    preferences = SharedPreferencesAsync();
    store = SharedPreferencesTimetableSyncStore(preferences);
  });

  test('a day never synchronised has no date', () async {
    expect(await store.lastSync(tStudentId, tToday), isNull);
  });

  test('saves one date per day of the period', () async {
    await store.save(tStudentId, tThisWeek, tNow);

    expect(await preferences.getKeys(), {
      for (final day in [
        '2026-11-30',
        '2026-12-01',
        '2026-12-02',
        '2026-12-03',
        '2026-12-04',
        '2026-12-05',
        '2026-12-06',
      ])
        'timetable.lastSyncedAt.$tStudentId.$day',
    });
  });

  test('a synchronised week covers each of its days', () async {
    await store.save(tStudentId, tThisWeek, tNow);

    expect(await store.lastSync(tStudentId, tThisWeek), tNow);
    expect(await store.lastSync(tStudentId, thursday), tNow);
  });

  test('a partly synchronised week has no date', () async {
    await store.save(tStudentId, tToday, tNow);

    expect(await store.lastSync(tStudentId, tThisWeek), isNull);
  });

  test('gives the oldest date of the days of the period', () async {
    final later = tNow.add(const Duration(hours: 2));

    await store.save(tStudentId, tThisWeek, tNow);
    await store.save(tStudentId, thursday, later);

    expect(await store.lastSync(tStudentId, tThisWeek), tNow);
    expect(await store.lastSync(tStudentId, thursday), later);
  });

  test('each student has their own dates', () async {
    await store.save(tStudentId, tToday, tNow);

    expect(await store.lastSync('student-2', tToday), isNull);
  });

  test('saving removes the dates older than 60 days, and only them', () async {
    final syncedAt60Days = tNow.subtract(const Duration(days: 60));
    final syncedBefore = syncedAt60Days.subtract(const Duration(minutes: 1));
    await preferences.setString('settings.languageCode', 'hr');
    await store.save('student-2', tToday, syncedBefore);
    await store.save(tStudentId, tToday, syncedAt60Days);

    await store.save(tStudentId, thursday, tNow);

    expect(await store.lastSync('student-2', tToday), isNull);
    expect(await store.lastSync(tStudentId, tToday), syncedAt60Days);
    expect(await store.lastSync(tStudentId, thursday), tNow);
    expect(await preferences.getKeys(), hasLength(3));
    expect(await preferences.getString('settings.languageCode'), 'hr');
  });
}
