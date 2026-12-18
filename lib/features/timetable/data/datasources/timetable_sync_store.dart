import 'package:shared_preferences/shared_preferences.dart';
import 'package:uniconnect/features/timetable/domain/entities/date_range.dart';

/// Where the dates of the last synchronisation of the students' timetables
/// are saved between launches, day by day. Implementations may throw.
abstract interface class TimetableSyncStore {
  /// When the timetable of [studentId] was last read from the server for
  /// [range]: the oldest date among its days, or `null` if at least one of
  /// them was never synchronised.
  Future<DateTime?> lastSync(String studentId, DateRange range);

  /// Saves that every day of [range] was read from the server at
  /// [syncedAt], and forgets the dates that are too old.
  Future<void> save(String studentId, DateRange range, DateTime syncedAt);
}

/// [TimetableSyncStore] backed by shared_preferences, with one entry per
/// student and day: `timetable.lastSyncedAt.<studentId>.<yyyy-MM-dd>`.
class SharedPreferencesTimetableSyncStore implements TimetableSyncStore {
  const SharedPreferencesTimetableSyncStore(this._preferences);

  static const String keyPrefix = 'timetable.lastSyncedAt.';

  /// Entries synchronised longer ago are removed, for every student, so
  /// that the storage does not grow forever.
  static const Duration maxAge = Duration(days: 60);

  final SharedPreferencesAsync _preferences;

  @override
  Future<DateTime?> lastSync(String studentId, DateRange range) async {
    final dates = await Future.wait([
      for (final day in range.days) _preferences.getInt(_key(studentId, day)),
    ]);
    int? oldest;
    for (final date in dates) {
      if (date == null) return null;
      if (oldest == null || date < oldest) oldest = date;
    }
    return oldest == null ? null : DateTime.fromMillisecondsSinceEpoch(oldest);
  }

  @override
  Future<void> save(
    String studentId,
    DateRange range,
    DateTime syncedAt,
  ) async {
    await Future.wait([
      for (final day in range.days)
        _preferences.setInt(
          _key(studentId, day),
          syncedAt.millisecondsSinceEpoch,
        ),
    ]);
    await _removeSyncedBefore(syncedAt.subtract(maxAge));
  }

  Future<void> _removeSyncedBefore(DateTime limit) async {
    final entries = await _preferences.getAll();
    await Future.wait([
      for (final MapEntry(:key, :value) in entries.entries)
        if (key.startsWith(keyPrefix) &&
            value is int &&
            value < limit.millisecondsSinceEpoch)
          _preferences.remove(key),
    ]);
  }

  static String _key(String studentId, DateTime day) {
    final date = day.toIso8601String().substring(0, 'yyyy-MM-dd'.length);
    return '$keyPrefix$studentId.$date';
  }
}
