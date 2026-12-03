import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/notifications/domain/repositories/notification_repository.dart';

/// Registers the current device's FCM token for the signed-in user.
class RegisterFcmToken extends UseCase<String?, String> {
  const RegisterFcmToken(this._repository);

  final NotificationRepository _repository;

  @override
  Future<Result<String?>> call(String userId) {
    return _repository.registerDeviceToken(userId);
  }
}
