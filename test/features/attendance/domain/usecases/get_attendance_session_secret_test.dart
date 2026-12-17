import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/domain/repositories/attendance_session_repository.dart';
import 'package:uniconnect/features/attendance/domain/usecases/get_attendance_session_secret.dart';

class MockAttendanceSessionRepository extends Mock
    implements AttendanceSessionRepository {}

void main() {
  late MockAttendanceSessionRepository repository;
  late GetAttendanceSessionSecret useCase;

  setUp(() {
    repository = MockAttendanceSessionRepository();
    useCase = GetAttendanceSessionSecret(repository);
  });

  test('reads the secret for the requested session', () async {
    when(() => repository.readSessionSecret('s1'))
        .thenAnswer((_) async => const Success('secret'));
    expect(await useCase('s1'), const Success('secret'));
    verify(() => repository.readSessionSecret('s1')).called(1);
  });

  test('preserves a repository failure', () async {
    when(() => repository.readSessionSecret('s1'))
        .thenAnswer((_) async => const Failure(NetworkFailure()));
    expect(await useCase('s1'), const Failure<String>(NetworkFailure()));
  });
}
