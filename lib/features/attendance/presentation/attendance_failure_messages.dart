import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/features/attendance/domain/failures/attendance_failures.dart';

/// What the professor was doing when an attendance action failed; it picks
/// the message of an unexpected error.
enum AttendanceAction { loadLectures, openSession, closeSession }

/// Localized messages of the failures of the attendance feature.
extension AttendanceFailureMessages on AppLocalizations {
  String attendanceFailureMessage(AppFailure failure, AttendanceAction action) {
    return switch (failure) {
      NotLectureProfessorFailure() => attendanceSessionErrorNotProfessor,
      CancelledLectureFailure() => attendanceSessionErrorCancelled,
      InvalidQrCodeFailure() => attendanceCheckInErrorInvalid,
      ExpiredQrCodeFailure() => attendanceCheckInErrorExpired,
      ClosedAttendanceSessionFailure() => attendanceCheckInErrorClosed,
      WrongCourseFailure() => attendanceCheckInErrorWrongCourse,
      OutsideAttendanceAreaFailure() => attendanceCheckInErrorOutsideArea,
      _ => failureMessage(
        failure,
        unexpected: switch (action) {
          AttendanceAction.loadLectures => attendanceSessionErrorLoad,
          AttendanceAction.openSession => attendanceSessionErrorOpen,
          AttendanceAction.closeSession => attendanceSessionErrorClose,
        },
      ),
    };
  }
}
