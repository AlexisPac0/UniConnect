part of 'sign_out_cubit.dart';

sealed class SignOutState extends Equatable {
  const SignOutState();

  @override
  List<Object?> get props => [];
}

/// Nothing is happening: the button can be used.
final class SignOutIdle extends SignOutState {
  const SignOutIdle();
}

final class SignOutInProgress extends SignOutState {
  const SignOutInProgress();
}

/// The sign-out failed because of [failure]; the button translates it.
final class SignOutError extends SignOutState {
  const SignOutError(this.failure);

  final AppFailure failure;

  @override
  List<Object?> get props => [failure];
}
