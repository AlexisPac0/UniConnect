import 'package:uniconnect/core/error/failure.dart';

/// A professor tried to open attendance for a lecture that is not theirs.
class NotLectureProfessorFailure extends AppFailure {
  const NotLectureProfessorFailure([
    super.message = 'You can only take attendance for your own lectures.',
  ]);
}

/// Attendance cannot be taken for a cancelled lecture.
class CancelledLectureFailure extends AppFailure {
  const CancelledLectureFailure([
    super.message = 'This lecture is cancelled.',
  ]);
}

/// A student check-in violated one of the domain business rules (SCRUM-41).
sealed class CheckInFailure extends AppFailure {
  const CheckInFailure(super.message);
}

/// The attendance session is closed and no longer accepts check-ins.
final class AttendanceSessionClosedFailure extends CheckInFailure {
  const AttendanceSessionClosedFailure([
    super.message = 'This attendance session is closed.',
  ]);
}

/// The scanned QR token is malformed, forged, or belongs to another session.
final class InvalidQrTokenFailure extends CheckInFailure {
  const InvalidQrTokenFailure([super.message = 'This QR code is invalid.']);
}

/// The scanned QR token was signed for this session but its window has expired.
final class QrCodeExpiredFailure extends CheckInFailure {
  const QrCodeExpiredFailure([
    super.message = 'This QR code has expired. Please scan the latest code.',
  ]);
}

/// The student is not enrolled in the course of this attendance session.
final class StudentNotEnrolledFailure extends CheckInFailure {
  const StudentNotEnrolledFailure([
    super.message = 'You are not enrolled in this course.',
  ]);
}

/// The student has already checked in to this attendance session.
final class AlreadyCheckedInFailure extends CheckInFailure {
  const AlreadyCheckedInFailure([
    super.message = 'You have already checked in to this session.',
  ]);
}

/// The student's reported location is outside the session geofence.
final class OutsideGeofenceFailure extends CheckInFailure {
  const OutsideGeofenceFailure([
    super.message = 'You are outside the allowed area for this lecture.',
  ]);
}
