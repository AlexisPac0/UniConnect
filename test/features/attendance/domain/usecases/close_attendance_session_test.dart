import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/repositories/attendance_session_repository.dart';
import 'package:uniconnect/features/attendance/domain/usecases/close_attendance_session.dart';

import '../../fixtures.dart';

class MockAttendanceSessionRepository extends Mock
    implements AttendanceSessionRepository {}

void main() {
  late MockAttendanceSessionRepository repository;
  late CloseAttendanceSession useCase;

  setUp(() {
    repository = MockAttendanceSessionRepository();
    useCase = CloseAttendanceSession(repository);
  });

  test('closes an open session', () async {
    when(
      () => repository.closeSession(tOpenSession),
    ).thenAnswer((_) async => Success(tClosedSession));

    expect(await useCase(tOpenSession), Success(tClosedSession));
    verify(() => repository.closeSession(tOpenSession)).called(1);
  });

  test('does nothing for a session that is already closed', () async {
    expect(await useCase(tClosedSession), Success(tClosedSession));
    verifyNoMoreInteractions(repository);
  });

  test('forwards the failure of the repository', () async {
    when(
      () => repository.closeSession(tOpenSession),
    ).thenAnswer((_) async => const Failure(NetworkFailure()));

    expect(
      await useCase(tOpenSession),
      const Failure<AttendanceSession>(NetworkFailure()),
    );
  });
}
