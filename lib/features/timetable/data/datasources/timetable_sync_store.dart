import 'package:shared_preferences/shared_preferences.dart';

/// Where the date of the last synchronisation of a student's timetable is
/// saved between launches. Implementations may throw.
abstract interface class TimetableSyncStore {
  /// When the timetable of [studentId] was last read from the server, or
  /// `null` if it never was.
  Future<DateTime?> read(String studentId);

  Future<void> write(String studentId, DateTime syncedAt);
}

/// [TimetableSyncStore] backed by shared_preferences.
class SharedPreferencesTimetableSyncStore implements TimetableSyncStore {
  const SharedPreferencesTimetableSyncStore();

  /// Prefix of the keys, followed by the student id.
  static const String keyPrefix = 'timetable.lastSyncedAt.';

  @override
  Future<DateTime?> read(String studentId) async {
    final preferences = await SharedPreferences.getInstance();
    final milliseconds = preferences.getInt('$keyPrefix$studentId');
    return milliseconds == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(milliseconds);
  }

  @override
  Future<void> write(String studentId, DateTime syncedAt) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(
      '$keyPrefix$studentId',
      syncedAt.millisecondsSinceEpoch,
    );
  }
}
