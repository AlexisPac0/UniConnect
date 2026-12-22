import 'package:uniconnect/features/attendance/domain/entities/attendance_entry.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/entities/geofence.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';

const tProfessorId = 'p1';

/// Thursday 17 December 2026, 10:00: "now" in the tests.
final tNow = DateTime(2026, 12, 17, 10);

/// Today 09:00 to 10:30, given by [tProfessorId].
final tLecture = Lecture(
  id: 'l1',
  courseId: 'c1',
  courseCode: 'CS302',
  courseName: 'Mobile Application Development',
  professorId: tProfessorId,
  professorName: 'Marko Martin',
  room: 'Lab B2',
  startTime: DateTime(2026, 12, 17, 9),
  endTime: DateTime(2026, 12, 17, 10, 30),
  status: LectureStatus.scheduled,
);

const tGeofence = Geofence(
  latitude: 45.8150,
  longitude: 15.9819,
  radiusMeters: 250,
);

final tOpenSession = AttendanceSession(
  id: 's1',
  lectureId: 'l1',
  courseId: 'c1',
  professorId: tProfessorId,
  status: AttendanceSessionStatus.open,
  openedAt: DateTime(2026, 12, 17, 9, 5),
  tokenRotationIntervalSeconds: 10,
  geofence: tGeofence,
);

final tClosedSession = AttendanceSession(
  id: 's1',
  lectureId: 'l1',
  courseId: 'c1',
  professorId: tProfessorId,
  status: AttendanceSessionStatus.closed,
  openedAt: DateTime(2026, 12, 17, 9, 5),
  closedAt: DateTime(2026, 12, 17, 10, 25),
  tokenRotationIntervalSeconds: 10,
  geofence: tGeofence,
);

/// Enrolled, nothing recorded yet.
const tNoCheckIn = AttendanceEntry(
  studentId: 'ana',
  studentName: 'Ana Anic',
  studentEmail: 'ana@uni.test',
);

/// Checked in by scanning the QR code at 09:12.
final tCheckedIn = AttendanceEntry(
  studentId: 'ivan',
  studentName: 'Ivan Ivic',
  studentEmail: 'ivan@uni.test',
  status: AttendanceStatus.present,
  checkInTime: DateTime(2026, 12, 17, 9, 12),
);

/// [tCheckedIn] marked absent by the professor at 09:40.
final tCorrected = AttendanceEntry(
  studentId: 'ivan',
  studentName: 'Ivan Ivic',
  studentEmail: 'ivan@uni.test',
  status: AttendanceStatus.absent,
  checkInTime: DateTime(2026, 12, 17, 9, 12),
  isManualCorrection: true,
  correctedAt: DateTime(2026, 12, 17, 9, 40),
);
