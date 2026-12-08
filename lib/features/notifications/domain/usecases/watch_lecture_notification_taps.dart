import 'package:uniconnect/features/notifications/domain/repositories/notification_repository.dart';

/// Streams `lectureId` values when the user taps a lecture notification.
class WatchLectureNotificationTaps {
  const WatchLectureNotificationTaps(this._repository);

  final NotificationRepository _repository;

  Stream<String> call() => _repository.watchNotificationTaps();
}
