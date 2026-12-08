part of 'password_reset_cubit.dart';

sealed class PasswordResetState extends Equatable {
  const PasswordResetState();

  @override
  List<Object?> get props => [];
}

/// Waiting for the user to confirm their email.
final class PasswordResetInitial extends PasswordResetState {
  const PasswordResetInitial();
}

/// The reset email is being sent.
final class PasswordResetSending extends PasswordResetState {
  const PasswordResetSending();
}

/// The reset email was sent to [email].
final class PasswordResetSent extends PasswordResetState {
  const PasswordResetSent(this.email);

  final String email;

  @override
  List<Object?> get props => [email];
}

/// Sending failed. [message] can be shown to the user.
final class PasswordResetFailure extends PasswordResetState {
  const PasswordResetFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
