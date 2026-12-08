import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/timetable/data/datasources/lecture_data_source.dart';
import 'package:uniconnect/features/timetable/data/models/lecture_model.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/entities/taught_course.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:uniconnect/features/timetable/domain/repositories/lecture_repository.dart';

/// [LectureRepository] backed by a [LectureDataSource]. Converts every
/// thrown error into a `Failure`.
class LectureRepositoryImpl implements LectureRepository {
  const LectureRepositoryImpl(this._dataSource);

  final LectureDataSource _dataSource;

  @override
  Future<Result<List<TaughtCourse>>> getTaughtCourses(
    String professorId,
  ) async {
    try {
      final models = await _dataSource.getTaughtCourses(professorId);
      return Success([for (final model in models) model.toEntity()]);
    } on FirebaseException catch (error) {
      return Failure(
        _mapFirebaseError(
          error,
          fallbackMessage: 'Could not load your courses. Please try again.',
        ),
      );
    } catch (error) {
      return Failure(
        UnexpectedFailure(
          message: 'Could not load your courses. Please try again.',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<Lecture>> scheduleLecture({
    required TaughtCourse course,
    required String professorId,
    required String professorName,
    required String room,
    required DateTime startTime,
    required DateTime endTime,
    String? title,
  }) async {
    try {
      final created = await _dataSource.createLecture(
        LectureModel(
          id: '',
          courseId: course.id,
          courseCode: course.code,
          courseName: course.name,
          professorId: professorId,
          professorName: professorName,
          title: title,
          room: room,
          startTime: startTime,
          endTime: endTime,
          status: LectureStatus.scheduled,
        ),
      );
      return Success(created.toEntity());
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') {
        return const Failure(NotCourseProfessorFailure());
      }
      return Failure(
        _mapFirebaseError(
          error,
          fallbackMessage: 'Could not schedule the lecture. Please try again.',
        ),
      );
    } catch (error) {
      return Failure(
        UnexpectedFailure(
          message: 'Could not schedule the lecture. Please try again.',
          cause: error,
        ),
      );
    }
  }

  static AppFailure _mapFirebaseError(
    FirebaseException error, {
    required String fallbackMessage,
  }) {
    return switch (error.code) {
      'unavailable' || 'deadline-exceeded' => const NetworkFailure(),
      _ => UnexpectedFailure(message: fallbackMessage, cause: error),
    };
  }
}
