import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/auth/domain/failures/auth_failures.dart';
import 'package:uniconnect/features/auth/domain/repositories/auth_repository.dart';

/// Sends a password reset email through Firebase Authentication (SCRUM-27).
///
/// The email is trimmed. An empty email is rejected without calling the
/// backend.
class SendPasswordResetEmail extends UseCase<void, String> {
  const SendPasswordResetEmail(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<void>> call(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) {
      return const Failure(InvalidEmailFailure('Please enter your email.'));
    }
    return _repository.sendPasswordResetEmail(trimmed);
  }
}
