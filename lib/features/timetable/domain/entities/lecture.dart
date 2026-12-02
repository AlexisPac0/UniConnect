import 'package:equatable/equatable.dart';

/// Lifecycle of a [Lecture] (see docs/specs/firestore-data-model.md).
enum LectureStatus { scheduled, moved, cancelled }

/// A lecture of a course, at a given time and place. Lectures fill the
/// timetables of the course's professors and enrolled students (UC3, UC5).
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
    this.title,
    this.status = LectureStatus.scheduled,
  });

  /// Id of the Firestore document `lectures/{id}`.
  final String id;

  final String courseId;

  /// Copy of the course's code, e.g. `CS302`.
  final String courseCode;

  /// Copy of the course's name.
  final String courseName;

  /// Firebase Auth UID of the professor giving the lecture.
  final String professorId;

  final String professorName;

  /// Optional topic of this lecture, e.g. `Introduction to Flutter`.
  final String? title;

  /// e.g. `Amphi Turing`, `Lab B2`.
  final String room;

  final DateTime startTime;

  /// Always after [startTime].
  final DateTime endTime;

  final LectureStatus status;

  @override
  List<Object?> get props => [
    id,
    courseId,
    courseCode,
    courseName,
    professorId,
    professorName,
    title,
    room,
    startTime,
    endTime,
    status,
  ];
}
