import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/features/auth/domain/failures/auth_failures.dart';

/// Localized messages of the failures of the auth feature.
extension AuthFailureMessages on AppLocalizations {
  String signInFailureMessage(AppFailure failure) {
    return switch (failure) {
      // Before its parent type, InvalidCredentialsFailure.
      MissingCredentialsFailure() => authErrorMissingCredentials,
      InvalidCredentialsFailure() => authErrorInvalidCredentials,
      UserDisabledFailure() => authErrorUserDisabled,
      TooManyAttemptsFailure() => authErrorTooManyAttempts,
      _ => failureMessage(failure, unexpected: authErrorSignIn),
    };
  }

  String passwordResetFailureMessage(AppFailure failure) {
    return switch (failure) {
      // Before its parent type, InvalidEmailFailure.
      MissingEmailFailure() => authErrorMissingEmail,
      InvalidEmailFailure() => authErrorInvalidEmail,
      TooManyAttemptsFailure() => authErrorTooManyAttempts,
      _ => failureMessage(failure, unexpected: authErrorPasswordReset),
    };
  }

  String signOutFailureMessage(AppFailure failure) {
    return failureMessage(failure, unexpected: authErrorSignOut);
  }
}
