import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/auth/domain/failures/auth_failures.dart';
import 'package:uniconnect/features/auth/domain/repositories/auth_repository.dart';
import 'package:uniconnect/features/auth/domain/usecases/send_password_reset_email.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SendPasswordResetEmail useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = SendPasswordResetEmail(repository);
  });

  test('sends the reset email to the trimmed address', () async {
    when(
      () => repository.sendPasswordResetEmail('student@foi.hr'),
    ).thenAnswer((_) async => const Success<void>(null));

    final result = await useCase('  student@foi.hr ');

    expect(result, isA<Success<void>>());
    verify(() => repository.sendPasswordResetEmail('student@foi.hr')).called(1);
  });

  test('rejects an empty email without calling the repository', () async {
    final result = await useCase('   ');

    expect(result, isA<Failure<void>>());
    expect((result as Failure<void>).failure, isA<InvalidEmailFailure>());
    verifyNoMoreInteractions(repository);
  });

  test('forwards the failure returned by the repository', () async {
    when(
      () => repository.sendPasswordResetEmail('student@foi.hr'),
    ).thenAnswer((_) async => const Failure(NetworkFailure()));

    final result = await useCase('student@foi.hr');

    expect((result as Failure<void>).failure, const NetworkFailure());
  });
}
