import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';

/// What the user was doing when a timetable action failed; it picks the
/// message of an unexpected error.
enum TimetableAction { loadTimetable, loadLecture, loadCourses, schedule }

/// Localized messages of the failures of the timetable feature.
extension TimetableFailureMessages on AppLocalizations {
  String timetableFailureMessage(AppFailure failure, TimetableAction action) {
    return switch (failure) {
      LectureNotFoundFailure() => lectureErrorNotFound,
      MissingRoomFailure() => scheduleLectureRoomRequired,
      LectureEndsBeforeStartFailure() => scheduleLectureErrorEndBeforeStart,
      NotCourseProfessorFailure() => scheduleLectureErrorNotProfessor,
      _ => failureMessage(
        failure,
        unexpected: switch (action) {
          TimetableAction.loadTimetable => timetableErrorLoad,
          TimetableAction.loadLecture => lectureErrorLoad,
          TimetableAction.loadCourses => scheduleLectureErrorLoadCourses,
          TimetableAction.schedule => scheduleLectureErrorSchedule,
        },
      ),
    };
  }
}
