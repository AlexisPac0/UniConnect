import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/entities/taught_course.dart';

/// Contract of the lectures backend, implemented in the `data` layer.
///
/// Implementations must never throw: every error is returned as a `Failure`.
abstract interface class LectureRepository {
  /// The lectures of [studentId], sorted by start time.
  Future<Result<List<Lecture>>> getStudentLectures(String studentId);

  /// The lectures taught by [professorId], sorted by start time.
  Future<Result<List<Lecture>>> getProfessorLectures(String professorId);

  /// The courses taught by the professor [professorId], sorted by code.
  Future<Result<List<TaughtCourse>>> getTaughtCourses(String professorId);

  /// Creates a lecture of [course], in the `scheduled` status, and returns
  /// it with its new id. The values are expected to be valid already.
  Future<Result<Lecture>> scheduleLecture({
    required TaughtCourse course,
    required String professorId,
    required String professorName,
    required String room,
    required DateTime startTime,
    required DateTime endTime,
    String? title,
  });

  /// Changes the room and time of [lecture], preserving its original details.
  Future<Result<Lecture>> moveLecture({
    required Lecture lecture,
    required String room,
    required DateTime startTime,
    required DateTime endTime,
  });

  /// Marks [lecture] as cancelled, optionally recording [reason].
  Future<Result<Lecture>> cancelLecture({
    required Lecture lecture,
    String? reason,
  });
}
