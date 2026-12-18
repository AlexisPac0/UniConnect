import 'package:firebase_core/firebase_core.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/timetable/data/datasources/timetable_data_source.dart';
import 'package:uniconnect/features/timetable/data/datasources/timetable_sync_store.dart';
import 'package:uniconnect/features/timetable/domain/entities/date_range.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/entities/student_timetable.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:uniconnect/features/timetable/domain/repositories/timetable_repository.dart';

/// [TimetableRepository] backed by a [TimetableDataSource], with the date of
/// the last synchronisation of each day kept in a [TimetableSyncStore].
///
/// Converts models into entities and every thrown error into a `Failure`:
/// - Firestore `unavailable`: [NetworkFailure]; for the timetable, only if a
///   day of the period was never synchronised;
/// - Firestore `permission-denied`: [PermissionFailure] for the timetable,
///   [LectureNotFoundFailure] for one lecture (the rules deny a lecture that
///   does not exist as well as one of another course);
/// - missing lecture or Firestore `not-found`: [LectureNotFoundFailure];
/// - anything else, including an invalid document: [UnexpectedFailure].
class TimetableRepositoryImpl implements TimetableRepository {
  const TimetableRepositoryImpl(
    this._dataSource,
    this._syncStore, {
    DateTime Function() now = DateTime.now,
  }) : _now = now;

  final TimetableDataSource _dataSource;
  final TimetableSyncStore _syncStore;
  final DateTime Function() _now;

  @override
  Future<Result<StudentTimetable>> getStudentLectures(
    String studentId,
    DateRange range,
  ) async {
    try {
      final (:lectures, :isFromCache) = await _dataSource.getStudentLectures(
        studentId,
        range,
      );
      final lastSyncedAt = isFromCache
          ? await _lastSync(studentId, range)
          : await _saveSync(studentId, range);
      if (lastSyncedAt == null) return const Failure(NetworkFailure());
      return Success(
        StudentTimetable(
          lectures: [for (final model in lectures) model.toEntity()],
          isOffline: isFromCache,
          lastSyncedAt: lastSyncedAt,
        ),
      );
    } on FirebaseException catch (error) {
      return Failure(switch (error.code) {
        'unavailable' => const NetworkFailure(),
        'permission-denied' => const PermissionFailure(),
        _ => _unexpected('load your timetable', error),
      });
    } catch (error) {
      return Failure(_unexpected('load your timetable', error));
    }
  }

  @override
  Future<Result<Lecture>> getLecture(String lectureId) async {
    try {
      final model = await _dataSource.getLecture(lectureId);
      if (model == null) return const Failure(LectureNotFoundFailure());
      return Success(model.toEntity());
    } on FirebaseException catch (error) {
      return Failure(switch (error.code) {
        'unavailable' => const NetworkFailure(),
        'permission-denied' || 'not-found' => const LectureNotFoundFailure(),
        _ => _unexpected('load this lecture', error),
      });
    } catch (error) {
      return Failure(_unexpected('load this lecture', error));
    }
  }

  /// `null` when [range] was not fully synchronised, or when the storage
  /// fails: the cache may then miss lectures, and must not be shown.
  Future<DateTime?> _lastSync(String studentId, DateRange range) async {
    try {
      return await _syncStore.lastSync(studentId, range);
    } catch (_) {
      return null;
    }
  }

  /// Saves and returns the date of a read from the server. A failure of the
  /// storage is ignored: the lectures just read are still valid, they will
  /// only be missing offline.
  Future<DateTime> _saveSync(String studentId, DateRange range) async {
    final now = _now();
    try {
      await _syncStore.save(studentId, range, now);
    } catch (_) {}
    return now;
  }

  /// [what] completes the message: "Could not [what]."
  AppFailure _unexpected(String what, Object error) {
    return UnexpectedFailure(
      message: 'Could not $what. Please try again.',
      cause: error,
    );
  }
}
