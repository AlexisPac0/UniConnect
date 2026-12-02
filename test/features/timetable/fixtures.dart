import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/entities/taught_course.dart';

const tCourse = TaughtCourse(
  id: 'course-1',
  code: 'CS302',
  name: 'Mobile Application Development',
);

const tOtherCourse = TaughtCourse(
  id: 'course-2',
  code: 'CS101',
  name: 'Programming 1',
);

final tStart = DateTime(2026, 12, 3, 8);
final tEnd = DateTime(2026, 12, 3, 9, 30);

final tLecture = Lecture(
  id: 'lecture-1',
  courseId: 'course-1',
  courseCode: 'CS302',
  courseName: 'Mobile Application Development',
  professorId: 'prof-1',
  professorName: 'Ana Horvat',
  title: 'Introduction to Flutter',
  room: 'Amphi Turing',
  startTime: tStart,
  endTime: tEnd,
);
