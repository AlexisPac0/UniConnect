import 'package:uniconnect/core/error/failure.dart';

/// A professor tried to open attendance for a lecture that is not theirs.
class NotLectureProfessorFailure extends AppFailure {
  const NotLectureProfessorFailure([
    super.message = 'You can only take attendance for your own lectures.',
  ]);
}

/// Attendance cannot be taken for a cancelled lecture.
class CancelledLectureFailure extends AppFailure {
  const CancelledLectureFailure([super.message = 'This lecture is cancelled.']);
}

class InvalidQrCodeFailure extends AppFailure {
  const InvalidQrCodeFailure([
    super.message = 'This is not a valid UniConnect attendance QR code.',
  ]);
}

class ExpiredQrCodeFailure extends AppFailure {
  const ExpiredQrCodeFailure([
    super.message = 'This attendance QR code has expired.',
  ]);
}

class ClosedAttendanceSessionFailure extends AppFailure {
  const ClosedAttendanceSessionFailure([
    super.message = 'This attendance session is closed.',
  ]);
}

class WrongCourseFailure extends AppFailure {
  const WrongCourseFailure([
    super.message = 'You are not enrolled in this course.',
  ]);
}

class OutsideAttendanceAreaFailure extends AppFailure {
  const OutsideAttendanceAreaFailure([
    super.message = 'You are outside the attendance area.',
  ]);
}
