import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/timetable/domain/entities/date_range.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/entities/student_timetable.dart';

/// Access to the lectures. Never throws: every error is a `Failure`.
abstract interface class TimetableRepository {
  /// The lectures of the courses [studentId] is enrolled in that start in
  /// [range], sorted by start time. Cancelled and moved lectures are
  /// included.
  ///
  /// No lectures when the student has no course or no lecture in [range].
  ///
  /// Without network, the lectures last synchronised on this device are
  /// returned with `isOffline`, possibly none; `NetworkFailure` if a day of
  /// [range] was never synchronised.
  Future<Result<StudentTimetable>> getStudentLectures(
    String studentId,
    DateRange range,
  );

  /// The lecture [lectureId]. Fails with `LectureNotFoundFailure` when it
  /// does not exist or the user may not see it.
  Future<Result<Lecture>> getLecture(String lectureId);
}
