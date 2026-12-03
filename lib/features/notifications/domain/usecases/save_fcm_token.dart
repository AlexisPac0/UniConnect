import 'package:equatable/equatable.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/notifications/domain/repositories/notification_repository.dart';

class SaveFcmTokenParams extends Equatable {
  const SaveFcmTokenParams({required this.userId, required this.token});

  final String userId;
  final String token;

  @override
  List<Object?> get props => [userId, token];
}

/// Persists a refreshed FCM token for the signed-in user.
class SaveFcmToken extends UseCase<void, SaveFcmTokenParams> {
  const SaveFcmToken(this._repository);

  final NotificationRepository _repository;

  @override
  Future<Result<void>> call(SaveFcmTokenParams params) {
    return _repository.saveDeviceToken(
      userId: params.userId,
      token: params.token,
    );
  }
}
