import 'package:uniconnect/core/error/failure.dart';

/// The lecture does not exist, or the user may not see it.
///
/// Firestore answers "permission denied", not "not found", when a student
/// opens a lecture that does not exist or is not in one of their courses:
/// both cases are reported with this failure.
class LectureNotFoundFailure extends AppFailure {
  const LectureNotFoundFailure([
    super.message =
        'This lecture could not be found. It may have been removed, or it is '
        'not part of your courses.',
  ]);
}

/// The lecture entered by the user is not valid; the subclasses tell why.
abstract class InvalidLectureFailure extends AppFailure {
  const InvalidLectureFailure(super.message);
}

/// The room of the lecture was left empty.
class MissingRoomFailure extends InvalidLectureFailure {
  const MissingRoomFailure([super.message = 'Please enter a room.']);
}

/// The lecture ends before, or when, it starts.
class LectureEndsBeforeStartFailure extends InvalidLectureFailure {
  const LectureEndsBeforeStartFailure([
    super.message = 'The lecture must end after it starts.',
  ]);
}

/// A lecture that has already been cancelled cannot be changed again.
class LectureAlreadyCancelledFailure extends InvalidLectureFailure {
  const LectureAlreadyCancelledFailure([
    super.message = 'This lecture is already cancelled.',
  ]);
}

/// The requested move would not change the lecture.
class LectureUnchangedFailure extends InvalidLectureFailure {
  const LectureUnchangedFailure([
    super.message = 'Change the room, date, or time to continue.',
  ]);
}

/// The professor does not teach the course of the lecture. Firestore refuses
/// the write (see the `lectures` rules in firestore.rules).
class NotCourseProfessorFailure extends AppFailure {
  const NotCourseProfessorFailure([
    super.message = 'You can only schedule lectures for the courses you teach.',
  ]);
}
