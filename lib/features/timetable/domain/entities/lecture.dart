import 'package:equatable/equatable.dart';

/// Where a [Lecture] stands in its life cycle.
///
/// A lecture is never deleted when it does not take place: it is
/// [cancelled], so that students still see it, with its reason, in their
/// timetable.
enum LectureStatus {
  /// Takes place as planned.
  scheduled,

  /// Its room or time changed; the former ones are kept in
  /// [Lecture.previousDetails].
  moved,

  /// Does not take place; the reason is in [Lecture.cancellationReason].
  cancelled,
}

/// Room and time of a [Lecture] before it was moved.
///
/// Stored in the `previousDetails` map of the lecture document.
class PreviousLectureDetails extends Equatable {
  const PreviousLectureDetails({
    required this.room,
    required this.startTime,
    required this.endTime,
  });

  final String room;
  final DateTime startTime;
  final DateTime endTime;

  @override
  List<Object?> get props => [room, startTime, endTime];
}

/// One occurrence of a course: a lecture given by a professor in a room, at
/// a given time (UC3 to UC7).
///
/// Mirrors the Firestore document `lectures/{id}` (see
/// docs/specs/firestore-data-model.md). Shared by every screen that shows or
/// edits lectures: the student timetable (SCRUM-34), and scheduling, moving
/// and cancelling lectures (SCRUM-32, SCRUM-33).
///
/// The course code and name and the professor name are copies of the
/// `courses` and `users` documents, so that a timetable needs no extra read.
/// Whoever renames a course or a professor must update them.
///
/// When writing a lecture, keep these invariants, also checked by
/// `firestore.rules`:
/// - [endTime] is after [startTime] and [room] is not empty;
/// - [professorId] is one of the professors of the course;
/// - [courseId] never changes;
/// - a [LectureStatus.cancelled] lecture should have a [cancellationReason];
/// - a [LectureStatus.moved] lecture should keep its former room and time in
///   [previousDetails] (the first ones, if it is moved again).
///
/// All times are local [DateTime]s; the data layer converts them from and to
/// Firestore timestamps.
class Lecture extends Equatable {
  const Lecture({
    required this.id,
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.professorId,
    required this.professorName,
    required this.room,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.title,
    this.cancellationReason,
    this.previousDetails,
    this.createdAt,
    this.updatedAt,
  });

  /// Id of the Firestore document `lectures/{id}`.
  final String id;

  /// Id of the course (`courses/{id}`) this lecture belongs to.
  final String courseId;

  /// Copy of the course code, e.g. `CS302`.
  final String courseCode;

  /// Copy of the course name, e.g. `Mobile Application Development`.
  final String courseName;

  /// User id of the professor giving the lecture.
  final String professorId;

  /// Copy of the display name of the professor.
  final String professorName;

  /// Room name or number, e.g. `Lab B2`.
  final String room;

  final DateTime startTime;
  final DateTime endTime;
  final LectureStatus status;

  /// Optional topic of this lecture, e.g. `Navigation with go_router`.
  final String? title;

  /// Why the lecture is cancelled; only meaningful when [isCancelled].
  final String? cancellationReason;

  /// Room and time before the lecture was moved; only meaningful when
  /// [isMoved].
  final PreviousLectureDetails? previousDetails;

  /// Set by the server; `null` until a newly written lecture is saved.
  final DateTime? createdAt;

  /// Set by the server; `null` until a newly written lecture is saved.
  final DateTime? updatedAt;

  bool get isCancelled => status == LectureStatus.cancelled;

  bool get isMoved => status == LectureStatus.moved;

  @override
  List<Object?> get props => [
    id,
    courseId,
    courseCode,
    courseName,
    professorId,
    professorName,
    room,
    startTime,
    endTime,
    status,
    title,
    cancellationReason,
    previousDetails,
    createdAt,
    updatedAt,
  ];
}
