import 'package:firebase_core/firebase_core.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/notifications/data/datasources/fcm_token_data_source.dart';
import 'package:uniconnect/features/notifications/data/datasources/push_notification_data_source.dart';
import 'package:uniconnect/features/notifications/domain/repositories/notification_repository.dart';

/// [NotificationRepository] backed by FCM and Firestore.
class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl({
    required PushNotificationDataSource pushDataSource,
    required FcmTokenDataSource tokenDataSource,
  }) : _pushDataSource = pushDataSource,
       _tokenDataSource = tokenDataSource;

  final PushNotificationDataSource _pushDataSource;
  final FcmTokenDataSource _tokenDataSource;

  @override
  Future<Result<String?>> registerDeviceToken(String userId) async {
    try {
      final granted = await _pushDataSource.requestPermission();
      if (!granted) return const Success<String?>(null);

      final token = await _pushDataSource.getToken();
      if (token == null || token.trim().isEmpty) {
        return const Success<String?>(null);
      }

      await _tokenDataSource.addToken(userId, token);
      return Success<String?>(token);
    } on FirebaseException catch (error) {
      return Failure<String?>(_mapFirebaseException(error));
    } catch (error) {
      return Failure<String?>(UnexpectedFailure(cause: error));
    }
  }

  @override
  Future<Result<void>> saveDeviceToken({
    required String userId,
    required String token,
  }) async {
    if (token.trim().isEmpty) return const Success<void>(null);
    try {
      await _tokenDataSource.addToken(userId, token);
      return const Success<void>(null);
    } on FirebaseException catch (error) {
      return Failure<void>(_mapFirebaseException(error));
    } catch (error) {
      return Failure<void>(UnexpectedFailure(cause: error));
    }
  }

  @override
  Future<Result<void>> unregisterDeviceToken(String userId) async {
    try {
      final token = await _pushDataSource.getToken();
      if (token == null || token.trim().isEmpty) {
        return const Success<void>(null);
      }
      await _tokenDataSource.removeToken(userId, token);
      return const Success<void>(null);
    } on FirebaseException catch (error) {
      return Failure<void>(_mapFirebaseException(error));
    } catch (error) {
      return Failure<void>(UnexpectedFailure(cause: error));
    }
  }

  @override
  Stream<String> watchTokenRefresh() => _pushDataSource.onTokenRefresh;

  @override
  Future<String?> getInitialLectureId() async {
    final data = await _pushDataSource.getInitialMessageData();
    return _extractLectureId(data);
  }

  @override
  Stream<String> watchNotificationTaps() {
    return _pushDataSource.onMessageOpenedAppData
        .map(_extractLectureId)
        .where((lectureId) => lectureId != null)
        .cast<String>();
  }

  static String? _extractLectureId(Map<String, dynamic>? data) {
    if (data == null) return null;
    final raw = data['lectureId'];
    if (raw is! String) return null;
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static AppFailure _mapFirebaseException(FirebaseException error) {
    return switch (error.code) {
      'unavailable' || 'network-request-failed' => const NetworkFailure(),
      'permission-denied' => const PermissionFailure(),
      _ => UnexpectedFailure(cause: error),
    };
  }
}
