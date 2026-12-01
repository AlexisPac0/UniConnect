import 'package:firebase_core/firebase_core.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/timetable/data/datasources/timetable_data_source.dart';
import 'package:uniconnect/features/timetable/domain/entities/date_range.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:uniconnect/features/timetable/domain/repositories/timetable_repository.dart';

/// [TimetableRepository] backed by a [TimetableDataSource].
///
/// Converts models into entities and every thrown error into a `Failure`:
/// - Firestore `unavailable`: [NetworkFailure];
/// - Firestore `permission-denied`: [PermissionFailure] for the timetable,
///   [LectureNotFoundFailure] for one lecture (the rules deny a lecture that
///   does not exist as well as one of another course);
/// - missing lecture or Firestore `not-found`: [LectureNotFoundFailure];
/// - anything else, including an invalid document: [UnexpectedFailure].
class TimetableRepositoryImpl implements TimetableRepository {
  const TimetableRepositoryImpl(this._dataSource);

  final TimetableDataSource _dataSource;

  @override
  Future<Result<List<Lecture>>> getStudentLectures(
    String studentId,
    DateRange range,
  ) async {
    try {
      final models = await _dataSource.getStudentLectures(studentId, range);
      return Success([for (final model in models) model.toEntity()]);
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

  /// [what] completes the message: "Could not [what]."
  AppFailure _unexpected(String what, Object error) {
    return UnexpectedFailure(
      message: 'Could not $what. Please try again.',
      cause: error,
    );
  }
}
