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
  Future<Result<List<Lecture>>> getStudentLectures(String studentId) {
    return _getLectures(
      () => _dataSource.getStudentLectures(studentId),
      fallbackMessage: 'Could not load your timetable. Please try again.',
    );
  }

  @override
  Future<Result<List<Lecture>>> getProfessorLectures(String professorId) {
    return _getLectures(
      () => _dataSource.getProfessorLectures(professorId),
      fallbackMessage: 'Could not load your lectures. Please try again.',
    );
  }

  Future<Result<List<Lecture>>> _getLectures(
    Future<List<LectureModel>> Function() load, {
    required String fallbackMessage,
  }) async {
    try {
      final models = await load();
      return Success([for (final model in models) model.toEntity()]);
    } on FirebaseException catch (error) {
      return Failure(switch (error.code) {
        'permission-denied' => const PermissionFailure(),
        _ => _mapFirebaseError(error, fallbackMessage: fallbackMessage),
      });
    } catch (error) {
      return Failure(UnexpectedFailure(message: fallbackMessage, cause: error));
    }
  }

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

  @override
  Future<Result<Lecture>> moveLecture({
    required Lecture lecture,
    required String room,
    required DateTime startTime,
    required DateTime endTime,
  }) {
    final previous =
        lecture.previousDetails ??
        PreviousLectureDetails(
          room: lecture.room,
          startTime: lecture.startTime,
          endTime: lecture.endTime,
        );
    return _updateLecture(
      LectureModel(
        id: lecture.id,
        courseId: lecture.courseId,
        courseCode: lecture.courseCode,
        courseName: lecture.courseName,
        professorId: lecture.professorId,
        professorName: lecture.professorName,
        title: lecture.title,
        room: room,
        startTime: startTime,
        endTime: endTime,
        status: LectureStatus.moved,
        previousDetails: previous,
        createdAt: lecture.createdAt,
        updatedAt: lecture.updatedAt,
      ),
      fallbackMessage: 'Could not move the lecture. Please try again.',
    );
  }

  @override
  Future<Result<Lecture>> cancelLecture({
    required Lecture lecture,
    String? reason,
  }) {
    return _updateLecture(
      LectureModel(
        id: lecture.id,
        courseId: lecture.courseId,
        courseCode: lecture.courseCode,
        courseName: lecture.courseName,
        professorId: lecture.professorId,
        professorName: lecture.professorName,
        title: lecture.title,
        room: lecture.room,
        startTime: lecture.startTime,
        endTime: lecture.endTime,
        status: LectureStatus.cancelled,
        cancellationReason: reason,
        previousDetails: lecture.previousDetails,
        createdAt: lecture.createdAt,
        updatedAt: lecture.updatedAt,
      ),
      fallbackMessage: 'Could not cancel the lecture. Please try again.',
    );
  }

  Future<Result<Lecture>> _updateLecture(
    LectureModel lecture, {
    required String fallbackMessage,
  }) async {
    try {
      final updated = await _dataSource.updateLecture(lecture);
      return Success(updated.toEntity());
    } on FirebaseException catch (error) {
      return Failure(switch (error.code) {
        'unavailable' || 'deadline-exceeded' => const NetworkFailure(),
        'permission-denied' => const NotCourseProfessorFailure(),
        'not-found' => const LectureNotFoundFailure(),
        _ => UnexpectedFailure(message: fallbackMessage, cause: error),
      });
    } catch (error) {
      return Failure(UnexpectedFailure(message: fallbackMessage, cause: error));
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
