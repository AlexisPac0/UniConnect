import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/data/datasources/attendance_session_data_source.dart';
import 'package:uniconnect/features/attendance/data/models/attendance_session_model.dart';
import 'package:uniconnect/features/attendance/data/repositories/attendance_session_repository_impl.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/failures/attendance_failures.dart';

import '../../fixtures.dart';

class MockAttendanceSessionDataSource extends Mock
    implements AttendanceSessionDataSource {}

AttendanceSessionModel modelOf(AttendanceSession session) {
  return AttendanceSessionModel(
    id: session.id,
    lectureId: session.lectureId,
    courseId: session.courseId,
    professorId: session.professorId,
    status: session.status,
    openedAt: session.openedAt,
    closedAt: session.closedAt,
    tokenRotationIntervalSeconds: session.tokenRotationIntervalSeconds,
    geofence: session.geofence,
  );
}

void main() {
  late MockAttendanceSessionDataSource dataSource;
  late AttendanceSessionRepositoryImpl repository;

  setUp(() {
    dataSource = MockAttendanceSessionDataSource();
    repository = AttendanceSessionRepositoryImpl(dataSource);
  });

  group('findOpenSession', () {
    test('returns the open session', () async {
      when(
        () => dataSource.findOpenSession(tLecture),
      ).thenAnswer((_) async => modelOf(tOpenSession));

      expect(
        await repository.findOpenSession(tLecture),
        Success<AttendanceSession?>(tOpenSession),
      );
    });

    test('returns null when the lecture has no open session', () async {
      when(
        () => dataSource.findOpenSession(tLecture),
      ).thenAnswer((_) async => null);

      expect(
        await repository.findOpenSession(tLecture),
        const Success<AttendanceSession?>(null),
      );
    });
  });

  test('openSession returns the session written', () async {
    when(
      () => dataSource.openSession(
        lecture: tLecture,
        professorId: tProfessorId,
        geofence: tGeofence,
        tokenRotationIntervalSeconds: 10,
      ),
    ).thenAnswer((_) async => modelOf(tOpenSession));

    final result = await repository.openSession(
      lecture: tLecture,
      professorId: tProfessorId,
      geofence: tGeofence,
      tokenRotationIntervalSeconds: 10,
    );

    expect(result, Success(tOpenSession));
  });

  test('closeSession closes the session by id', () async {
    when(
      () => dataSource.closeSession('s1'),
    ).thenAnswer((_) async => modelOf(tClosedSession));

    expect(await repository.closeSession(tOpenSession), Success(tClosedSession));
    verify(() => dataSource.closeSession('s1')).called(1);
  });

  group('readSessionSecret', () {
    test('returns the session secret', () async {
      when(() => dataSource.readSessionSecret('s1'))
          .thenAnswer((_) async => 'secret');
      expect(await repository.readSessionSecret('s1'), const Success('secret'));
    });

    test('maps permission errors to a failure', () async {
      when(() => dataSource.readSessionSecret('s1')).thenThrow(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      );
      expect(
        await repository.readSessionSecret('s1'),
        const Failure<String>(NotLectureProfessorFailure()),
      );
    });
  });

  group('errors', () {
    Future<AppFailure> closeFailure(Object error) async {
      when(() => dataSource.closeSession('s1')).thenThrow(error);
      final result = await repository.closeSession(tOpenSession);
      expect(result, isA<Failure<AttendanceSession>>());
      return (result as Failure<AttendanceSession>).failure;
    }

    FirebaseException firebaseError(String code) {
      return FirebaseException(plugin: 'cloud_firestore', code: code);
    }

    test('permission-denied means the lecture is not theirs', () async {
      expect(
        await closeFailure(firebaseError('permission-denied')),
        isA<NotLectureProfessorFailure>(),
      );
    });

    test('unavailable is a network failure', () async {
      expect(
        await closeFailure(firebaseError('unavailable')),
        isA<NetworkFailure>(),
      );
    });

    test('other errors are unexpected failures', () async {
      final error = StateError('missing');

      final failure = await closeFailure(error);

      expect(failure, isA<UnexpectedFailure>());
      expect((failure as UnexpectedFailure).cause, same(error));
    });
  });
}
