import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/failures/attendance_failures.dart';
import 'package:uniconnect/features/attendance/domain/repositories/attendance_session_repository.dart';
import 'package:uniconnect/features/attendance/domain/usecases/open_attendance_session.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';

import '../../fixtures.dart';

class MockAttendanceSessionRepository extends Mock
    implements AttendanceSessionRepository {}

void main() {
  late MockAttendanceSessionRepository repository;
  late OpenAttendanceSession useCase;

  setUpAll(() {
    registerFallbackValue(tLecture);
    registerFallbackValue(tGeofence);
  });

  setUp(() {
    repository = MockAttendanceSessionRepository();
    useCase = OpenAttendanceSession(repository, geofence: tGeofence);
  });

  void stubOpen() {
    when(
      () => repository.openSession(
        lecture: any(named: 'lecture'),
        professorId: any(named: 'professorId'),
        geofence: any(named: 'geofence'),
        tokenRotationIntervalSeconds: any(
          named: 'tokenRotationIntervalSeconds',
        ),
      ),
    ).thenAnswer((_) async => Success(tOpenSession));
  }

  void verifyNeverOpened() {
    verifyNever(
      () => repository.openSession(
        lecture: any(named: 'lecture'),
        professorId: any(named: 'professorId'),
        geofence: any(named: 'geofence'),
        tokenRotationIntervalSeconds: any(
          named: 'tokenRotationIntervalSeconds',
        ),
      ),
    );
  }

  test('opens a new session when the lecture has none', () async {
    when(
      () => repository.findOpenSession(tLecture),
    ).thenAnswer((_) async => const Success(null));
    stubOpen();

    final result = await useCase(
      OpenAttendanceSessionParams(lecture: tLecture, professorId: tProfessorId),
    );

    expect(result, Success(tOpenSession));
    verify(
      () => repository.openSession(
        lecture: tLecture,
        professorId: tProfessorId,
        geofence: tGeofence,
        tokenRotationIntervalSeconds: 10,
      ),
    ).called(1);
  });

  test('returns the session already open instead of a second one', () async {
    when(
      () => repository.findOpenSession(tLecture),
    ).thenAnswer((_) async => Success(tOpenSession));

    final result = await useCase(
      OpenAttendanceSessionParams(lecture: tLecture, professorId: tProfessorId),
    );

    expect(result, Success(tOpenSession));
    verifyNeverOpened();
  });

  test('refuses a lecture given by another professor', () async {
    final result = await useCase(
      OpenAttendanceSessionParams(lecture: tLecture, professorId: 'p2'),
    );

    expect(
      result,
      const Failure<AttendanceSession>(NotLectureProfessorFailure()),
    );
    verifyNoMoreInteractions(repository);
  });

  test('refuses a cancelled lecture', () async {
    final cancelled = Lecture(
      id: tLecture.id,
      courseId: tLecture.courseId,
      courseCode: tLecture.courseCode,
      courseName: tLecture.courseName,
      professorId: tProfessorId,
      professorName: tLecture.professorName,
      room: tLecture.room,
      startTime: tLecture.startTime,
      endTime: tLecture.endTime,
      status: LectureStatus.cancelled,
    );

    final result = await useCase(
      OpenAttendanceSessionParams(
        lecture: cancelled,
        professorId: tProfessorId,
      ),
    );

    expect(result, const Failure<AttendanceSession>(CancelledLectureFailure()));
    verifyNoMoreInteractions(repository);
  });

  test('stops when the open session cannot be checked', () async {
    when(
      () => repository.findOpenSession(tLecture),
    ).thenAnswer((_) async => const Failure(NetworkFailure()));

    final result = await useCase(
      OpenAttendanceSessionParams(lecture: tLecture, professorId: tProfessorId),
    );

    expect(result, const Failure<AttendanceSession>(NetworkFailure()));
    verifyNeverOpened();
  });
}
