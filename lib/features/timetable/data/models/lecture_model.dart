import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';

/// Data representation of a [Lecture], as stored in the Firestore document
/// `lectures/{id}` (see docs/specs/firestore-data-model.md).
class LectureModel {
  const LectureModel({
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

  final String id;
  final String courseId;
  final String courseCode;
  final String courseName;
  final String professorId;
  final String professorName;
  final String? title;
  final String room;
  final DateTime startTime;
  final DateTime endTime;
  final LectureStatus status;

  /// Fields of the document, without `id`, `createdAt` and `updatedAt`,
  /// which the data source sets. `title` is left out when there is none.
  Map<String, dynamic> toMap() {
    return {
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      'professorId': professorId,
      'professorName': professorName,
      if (title != null) 'title': title,
      'room': room,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'status': status.name,
    };
  }

  LectureModel withId(String newId) {
    return LectureModel(
      id: newId,
      courseId: courseId,
      courseCode: courseCode,
      courseName: courseName,
      professorId: professorId,
      professorName: professorName,
      title: title,
      room: room,
      startTime: startTime,
      endTime: endTime,
      status: status,
    );
  }

  Lecture toEntity() {
    return Lecture(
      id: id,
      courseId: courseId,
      courseCode: courseCode,
      courseName: courseName,
      professorId: professorId,
      professorName: professorName,
      title: title,
      room: room,
      startTime: startTime,
      endTime: endTime,
      status: status,
    );
  }
}
