import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/auth/domain/failures/auth_failures.dart';
import 'package:uniconnect/features/auth/domain/usecases/send_password_reset_email.dart';
import 'package:uniconnect/features/auth/presentation/cubit/password_reset_cubit.dart';

class MockSendPasswordResetEmail extends Mock
    implements SendPasswordResetEmail {}

void main() {
  late MockSendPasswordResetEmail sendPasswordResetEmail;

  setUp(() => sendPasswordResetEmail = MockSendPasswordResetEmail());

  test('initial state is PasswordResetInitial', () {
    expect(
      PasswordResetCubit(sendPasswordResetEmail).state,
      const PasswordResetInitial(),
    );
  });

  blocTest<PasswordResetCubit, PasswordResetState>(
    'emits [Sending, Sent] with the trimmed email on success',
    setUp: () => when(
      () => sendPasswordResetEmail(' student@foi.hr '),
    ).thenAnswer((_) async => const Success<void>(null)),
    build: () => PasswordResetCubit(sendPasswordResetEmail),
    act: (cubit) => cubit.send(' student@foi.hr '),
    expect: () => const [
      PasswordResetSending(),
      PasswordResetSent('student@foi.hr'),
    ],
  );

  blocTest<PasswordResetCubit, PasswordResetState>(
    'emits [Sending, Failure] with the failure message',
    setUp: () => when(
      () => sendPasswordResetEmail('not-an-email'),
    ).thenAnswer((_) async => const Failure(InvalidEmailFailure())),
    build: () => PasswordResetCubit(sendPasswordResetEmail),
    act: (cubit) => cubit.send('not-an-email'),
    expect: () => [
      const PasswordResetSending(),
      PasswordResetFailure(const InvalidEmailFailure().message),
    ],
  );

  blocTest<PasswordResetCubit, PasswordResetState>(
    'can try again after a failure',
    setUp: () => when(
      () => sendPasswordResetEmail('student@foi.hr'),
    ).thenAnswer((_) async => const Failure(NetworkFailure())),
    build: () => PasswordResetCubit(sendPasswordResetEmail),
    seed: () => const PasswordResetFailure('Please enter your email.'),
    act: (cubit) => cubit.send('student@foi.hr'),
    expect: () => [
      const PasswordResetSending(),
      PasswordResetFailure(const NetworkFailure().message),
    ],
  );

  for (final done in const <PasswordResetState>[
    PasswordResetSending(),
    PasswordResetSent('student@foi.hr'),
  ]) {
    blocTest<PasswordResetCubit, PasswordResetState>(
      'ignores a new request while in ${done.runtimeType}',
      build: () => PasswordResetCubit(sendPasswordResetEmail),
      seed: () => done,
      act: (cubit) => cubit.send('student@foi.hr'),
      expect: () => const <PasswordResetState>[],
      verify: (_) => verifyNever(() => sendPasswordResetEmail(any())),
    );
  }
}
