import 'package:uniconnect/core/result/result.dart';

/// Contract for registering FCM device tokens and listening to lecture
/// notification taps.
///
/// Implementations must never throw on token registration: errors are returned
/// as a `Failure`.
abstract interface class NotificationRepository {
  /// Requests notification permission if needed, fetches the current FCM
  /// device token, and stores it on `users/{userId}.fcmTokens`.
  ///
  /// Returns `null` when permission is denied or no token is available.
  Future<Result<String?>> registerDeviceToken(String userId);

  /// Stores a refreshed [token] on `users/{userId}.fcmTokens`.
  Future<Result<void>> saveDeviceToken({
    required String userId,
    required String token,
  });

  /// Removes the current device's FCM token from `users/{userId}.fcmTokens`.
  Future<Result<void>> unregisterDeviceToken(String userId);

  /// Emits new FCM tokens whenever the platform rotates the device token.
  Stream<String> watchTokenRefresh();

  /// Returns the `lectureId` from the notification that launched the app from
  /// a terminated state, or `null` if the app was not opened from one.
  Future<String?> getInitialLectureId();

  /// Emits the `lectureId` whenever the user taps a lecture notification while
  /// the app is running in the background or foreground.
  Stream<String> watchNotificationTaps();
}
