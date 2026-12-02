import 'package:uniconnect/core/error/failure.dart';

/// The lecture entered by the user is not valid (missing room, end time
/// before the start time...).
class InvalidLectureFailure extends AppFailure {
  const InvalidLectureFailure(super.message);
}

/// The professor does not teach the course of the lecture. Firestore refuses
/// the write (see the `lectures` rules in firestore.rules).
class NotCourseProfessorFailure extends AppFailure {
  const NotCourseProfessorFailure([
    super.message = 'You can only schedule lectures for the courses you teach.',
  ]);
}
