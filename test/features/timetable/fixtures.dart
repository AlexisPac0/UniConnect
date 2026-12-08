import 'package:uniconnect/features/timetable/domain/entities/date_range.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/entities/taught_course.dart';

const tStudentId = 'student-1';

/// Wednesday 2 December 2026, 08:00: "now" in the tests.
final tNow = DateTime(2026, 12, 2, 8);

final tToday = DateRange.day(tNow);

/// Monday 30 November to Sunday 6 December 2026.
final tThisWeek = DateRange.week(tNow);

/// Wednesday 09:00 to 10:30.
final tMobileLecture = Lecture(
  id: 'l1',
  courseId: 'c1',
  courseCode: 'CS302',
  courseName: 'Mobile Application Development',
  professorId: 'p1',
  professorName: 'Marko Martin',
  room: 'Lab B2',
  startTime: DateTime(2026, 12, 2, 9),
  endTime: DateTime(2026, 12, 2, 10, 30),
  status: LectureStatus.scheduled,
  title: 'Navigation with go_router',
);

/// Wednesday 13:00 to 14:30, moved from Tuesday in Room A1.
final tMovedLecture = Lecture(
  id: 'l2',
  courseId: 'c2',
  courseCode: 'MAT101',
  courseName: 'Linear Algebra',
  professorId: 'p2',
  professorName: 'Ivan Novak',
  room: 'Amphi Turing',
  startTime: DateTime(2026, 12, 2, 13),
  endTime: DateTime(2026, 12, 2, 14, 30),
  status: LectureStatus.moved,
  previousDetails: PreviousLectureDetails(
    room: 'Room A1',
    startTime: DateTime(2026, 12, 1, 13),
    endTime: DateTime(2026, 12, 1, 14, 30),
  ),
);

/// Friday 09:00 to 10:30, cancelled.
final tCancelledLecture = Lecture(
  id: 'l3',
  courseId: 'c1',
  courseCode: 'CS302',
  courseName: 'Mobile Application Development',
  professorId: 'p1',
  professorName: 'Marko Martin',
  room: 'Lab B2',
  startTime: DateTime(2026, 12, 4, 9),
  endTime: DateTime(2026, 12, 4, 10, 30),
  status: LectureStatus.cancelled,
  cancellationReason: 'The professor is at a conference.',
);

// Scheduling a lecture (SCRUM-32).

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
  status: LectureStatus.scheduled,
);
