import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/features/courses/domain/failures/course_failures.dart';

/// What the administrator was doing when a course action failed; it picks
/// the message of an unexpected error.
enum CourseAction {
  load,
  create,
  save,
  delete,
  loadTeachers,
  updateTeachers,
  loadStudents,
  updateStudents,
}

/// Localized messages of the failures of the courses feature.
extension CourseFailureMessages on AppLocalizations {
  String courseFailureMessage(AppFailure failure, CourseAction action) {
    return switch (failure) {
      InvalidCourseFailure() => coursesErrorInvalid,
      CourseCodeTakenFailure() => coursesErrorCodeTaken,
      NotFoundFailure() => coursesErrorNotFound,
      _ => failureMessage(
        failure,
        unexpected: switch (action) {
          CourseAction.load => coursesErrorLoad,
          CourseAction.create => coursesErrorCreate,
          CourseAction.save => coursesErrorSave,
          CourseAction.delete => coursesErrorDelete,
          CourseAction.loadTeachers => courseTeachersErrorLoad,
          CourseAction.updateTeachers => courseTeachersErrorUpdate,
          CourseAction.loadStudents => courseStudentsErrorLoad,
          CourseAction.updateStudents => courseStudentsErrorUpdate,
        },
      ),
    };
  }
}
