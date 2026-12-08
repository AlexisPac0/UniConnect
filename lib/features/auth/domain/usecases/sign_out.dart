import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/auth/domain/repositories/auth_repository.dart';

/// Signs the current user out.
///
/// On success, the authentication state becomes `null`, which signs the app
/// session out: callers do not need to navigate themselves.
///
/// If [onBeforeSignOut] is provided, it runs as best-effort cleanup (e.g.
/// removing the device's FCM token) while the user is still authenticated,
/// without ever blocking sign-out on failure.
class SignOut extends UseCase<void, NoParams> {
  const SignOut(this._repository, {Future<void> Function()? onBeforeSignOut})
    : _onBeforeSignOut = onBeforeSignOut;

  final AuthRepository _repository;
  final Future<void> Function()? _onBeforeSignOut;

  @override
  Future<Result<void>> call(NoParams params) async {
    if (_onBeforeSignOut != null) {
      try {
        await _onBeforeSignOut();
      } catch (_) {
        // Best-effort cleanup: never block sign-out.
      }
    }
    return _repository.signOut();
  }
}
