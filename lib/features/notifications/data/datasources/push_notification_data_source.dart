import 'package:firebase_messaging/firebase_messaging.dart';

/// Low-level access to Firebase Cloud Messaging. Implementations may throw.
abstract interface class PushNotificationDataSource {
  /// Prompts the user for notification permissions when required by the OS.
  Future<bool> requestPermission();

  /// Returns the current FCM registration token for this device, if available.
  Future<String?> getToken();

  /// Emits new tokens whenever FCM rotates the device registration token.
  Stream<String> get onTokenRefresh;

  /// Returns the data payload of the notification that launched the app from
  /// a terminated state, if any.
  Future<Map<String, dynamic>?> getInitialMessageData();

  /// Emits the data payload of notifications tapped while the app is open or
  /// in the background.
  Stream<Map<String, dynamic>> get onMessageOpenedAppData;
}

/// [PushNotificationDataSource] backed by [FirebaseMessaging].
class FirebasePushNotificationDataSource implements PushNotificationDataSource {
  const FirebasePushNotificationDataSource(this._messaging);

  final FirebaseMessaging _messaging;

  @override
  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  // ignore: deprecated_member_use
  Future<String?> getToken() => _messaging.getToken();

  @override
  // ignore: deprecated_member_use
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  @override
  Future<Map<String, dynamic>?> getInitialMessageData() async {
    final message = await _messaging.getInitialMessage();
    return message?.data;
  }

  @override
  Stream<Map<String, dynamic>> get onMessageOpenedAppData =>
      FirebaseMessaging.onMessageOpenedApp.map((message) => message.data);
}
