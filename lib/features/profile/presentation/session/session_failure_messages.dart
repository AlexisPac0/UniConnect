import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/features/profile/domain/failures/profile_failures.dart';

/// Localized messages of the failures that sign the user out (see
/// `SessionController`), shown on the login screen.
extension SessionFailureMessages on AppLocalizations {
  String sessionFailureMessage(AppFailure failure) {
    return switch (failure) {
      ProfileNotFoundFailure() => profileErrorNotFound,
      InvalidRoleFailure() => profileErrorInvalidRole,
      _ => failureMessage(failure, unexpected: profileErrorLoad),
    };
  }
}
