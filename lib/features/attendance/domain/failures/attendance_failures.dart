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
