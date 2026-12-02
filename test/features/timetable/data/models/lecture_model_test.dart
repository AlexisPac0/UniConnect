import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/features/timetable/data/models/lecture_model.dart';
import 'package:uniconnect/features/timetable/data/models/taught_course_model.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';

import '../../fixtures.dart';

void main() {
  LectureModel model({String? title = 'Introduction to Flutter'}) {
    return LectureModel(
      id: 'lecture-1',
      courseId: 'course-1',
      courseCode: 'CS302',
      courseName: 'Mobile Application Development',
      professorId: 'prof-1',
      professorName: 'Ana Horvat',
      title: title,
      room: 'Amphi Turing',
      startTime: tStart,
      endTime: tEnd,
    );
  }

  group('LectureModel', () {
    test('toMap writes the fields of the Firestore data model', () {
      expect(model().toMap(), {
        'courseId': 'course-1',
        'courseCode': 'CS302',
        'courseName': 'Mobile Application Development',
        'professorId': 'prof-1',
        'professorName': 'Ana Horvat',
        'title': 'Introduction to Flutter',
        'room': 'Amphi Turing',
        'startTime': Timestamp.fromDate(tStart),
        'endTime': Timestamp.fromDate(tEnd),
        'status': 'scheduled',
      });
    });

    test('toMap leaves the title out when there is none', () {
      expect(model(title: null).toMap().containsKey('title'), isFalse);
    });

    test('toMap writes the status by name', () {
      const statuses = {
        LectureStatus.scheduled: 'scheduled',
        LectureStatus.moved: 'moved',
        LectureStatus.cancelled: 'cancelled',
      };
      statuses.forEach((status, name) {
        final withStatus = LectureModel(
          id: 'lecture-1',
          courseId: 'course-1',
          courseCode: 'CS302',
          courseName: 'Mobile Application Development',
          professorId: 'prof-1',
          professorName: 'Ana Horvat',
          room: 'Amphi Turing',
          startTime: tStart,
          endTime: tEnd,
          status: status,
        );
        expect(withStatus.toMap()['status'], name);
      });
    });

    test('withId only changes the id', () {
      final renamed = model().withId('lecture-2');

      expect(renamed.id, 'lecture-2');
      expect(renamed.toMap(), model().toMap());
    });

    test('toEntity copies every field', () {
      expect(model().toEntity(), tLecture);
    });
  });

  group('TaughtCourseModel', () {
    test('reads the code and the name, ignoring other fields', () {
      final course = TaughtCourseModel.fromMap('course-1', {
        'code': 'CS302',
        'name': 'Mobile Application Development',
        'semester': '2026-FALL',
        'professorIds': ['prof-1'],
      });

      expect(course.toEntity(), tCourse);
    });

    for (final map in <Map<String, dynamic>>[
      {'name': 'Mobile Application Development'},
      {'code': 'CS302'},
      {'code': 302, 'name': 'Mobile Application Development'},
    ]) {
      test('throws a FormatException for $map', () {
        expect(
          () => TaughtCourseModel.fromMap('course-1', map),
          throwsFormatException,
        );
      });
    }
  });
}
