import 'package:uniconnect/features/notifications/domain/repositories/notification_repository.dart';

/// Reads the `lectureId` from the notification that cold-started the app.
class GetInitialLectureNotification {
  const GetInitialLectureNotification(this._repository);

  final NotificationRepository _repository;

  Future<String?> call() => _repository.getInitialLectureId();
}
