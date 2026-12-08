import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/notifications/domain/repositories/notification_repository.dart';

/// Removes the current device's FCM token from the signed-in user's profile.
class UnregisterFcmToken extends UseCase<void, String> {
  const UnregisterFcmToken(this._repository);

  final NotificationRepository _repository;

  @override
  Future<Result<void>> call(String userId) {
    return _repository.unregisterDeviceToken(userId);
  }
}
