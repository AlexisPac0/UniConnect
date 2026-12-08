import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect/features/timetable/data/models/lecture_model.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';

/// The fields of the Firestore document of [lecture], as written by the
/// professors' screens.
Map<String, dynamic> lectureDocument(Lecture lecture) {
  return {
    'id': lecture.id,
    'courseId': lecture.courseId,
    'courseCode': lecture.courseCode,
    'courseName': lecture.courseName,
    'professorId': lecture.professorId,
    'professorName': lecture.professorName,
    'title': lecture.title,
    'room': lecture.room,
    'startTime': Timestamp.fromDate(lecture.startTime),
    'endTime': Timestamp.fromDate(lecture.endTime),
    'status': lecture.status.name,
    'cancellationReason': lecture.cancellationReason,
    'previousDetails': switch (lecture.previousDetails) {
      null => null,
      final previous => {
        'room': previous.room,
        'startTime': Timestamp.fromDate(previous.startTime),
        'endTime': Timestamp.fromDate(previous.endTime),
      },
    },
    'createdAt': switch (lecture.createdAt) {
      null => null,
      final createdAt => Timestamp.fromDate(createdAt),
    },
    'updatedAt': switch (lecture.updatedAt) {
      null => null,
      final updatedAt => Timestamp.fromDate(updatedAt),
    },
  };
}

LectureModel lectureModel(Lecture lecture) {
  return LectureModel.fromMap(lecture.id, lectureDocument(lecture));
}
