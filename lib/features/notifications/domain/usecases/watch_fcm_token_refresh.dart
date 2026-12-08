import 'package:uniconnect/features/notifications/domain/repositories/notification_repository.dart';

/// Streams refreshed FCM device tokens.
class WatchFcmTokenRefresh {
  const WatchFcmTokenRefresh(this._repository);

  final NotificationRepository _repository;

  Stream<String> call() => _repository.watchTokenRefresh();
}
