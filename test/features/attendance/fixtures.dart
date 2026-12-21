import 'dart:convert';

import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/entities/geo_location.dart';
import 'package:uniconnect/features/attendance/domain/entities/geofence.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';

const tProfessorId = 'p1';
const tStudentId = 'st1';

/// Deterministic 32-byte base64url QR signing secret for tests.
final tSessionSecret = base64UrlEncode(List<int>.filled(32, 7));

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

/// ~111 m north of [tGeofence] center (well inside the 250 m radius).
const tInsideLocation = GeoLocation(
  latitude: 45.8160,
  longitude: 15.9819,
  accuracyMeters: 8,
);

/// ~556 m north of [tGeofence] center (outside the 250 m radius).
const tOutsideLocation = GeoLocation(
  latitude: 45.8200,
  longitude: 15.9819,
  accuracyMeters: 8,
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
