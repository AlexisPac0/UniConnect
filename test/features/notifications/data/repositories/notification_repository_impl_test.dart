import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/notifications/data/datasources/fcm_token_data_source.dart';
import 'package:uniconnect/features/notifications/data/datasources/push_notification_data_source.dart';
import 'package:uniconnect/features/notifications/data/repositories/notification_repository_impl.dart';

class MockPushNotificationDataSource extends Mock
    implements PushNotificationDataSource {}

class MockFcmTokenDataSource extends Mock implements FcmTokenDataSource {}

void main() {
  late MockPushNotificationDataSource pushDataSource;
  late MockFcmTokenDataSource tokenDataSource;
  late NotificationRepositoryImpl repository;

  setUp(() {
    pushDataSource = MockPushNotificationDataSource();
    tokenDataSource = MockFcmTokenDataSource();
    repository = NotificationRepositoryImpl(
      pushDataSource: pushDataSource,
      tokenDataSource: tokenDataSource,
    );
  });

  group('registerDeviceToken', () {
    test('returns null without writing when permission is denied', () async {
      when(
        () => pushDataSource.requestPermission(),
      ).thenAnswer((_) async => false);

      final result = await repository.registerDeviceToken('user-1');

      expect(result, const Success<String?>(null));
      verifyNever(() => pushDataSource.getToken());
      verifyNever(() => tokenDataSource.addToken(any(), any()));
    });

    test('saves token to Firestore and returns it when granted', () async {
      when(
        () => pushDataSource.requestPermission(),
      ).thenAnswer((_) async => true);
      when(
        () => pushDataSource.getToken(),
      ).thenAnswer((_) async => 'fcm-token-123');
      when(
        () => tokenDataSource.addToken('user-1', 'fcm-token-123'),
      ).thenAnswer((_) async {});

      final result = await repository.registerDeviceToken('user-1');

      expect(result, const Success<String?>('fcm-token-123'));
      verify(() => tokenDataSource.addToken('user-1', 'fcm-token-123')).called(1);
    });

    test('maps FirebaseException unavailable to NetworkFailure', () async {
      when(
        () => pushDataSource.requestPermission(),
      ).thenAnswer((_) async => true);
      when(
        () => pushDataSource.getToken(),
      ).thenAnswer((_) async => 'fcm-token-123');
      when(
        () => tokenDataSource.addToken('user-1', 'fcm-token-123'),
      ).thenThrow(FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'));

      final result = await repository.registerDeviceToken('user-1');

      expect(result, isA<Failure<String?>>());
      expect((result as Failure<String?>).failure, isA<NetworkFailure>());
    });
  });

  group('unregisterDeviceToken', () {
    test('removes token from Firestore when available', () async {
      when(
        () => pushDataSource.getToken(),
      ).thenAnswer((_) async => 'fcm-token-123');
      when(
        () => tokenDataSource.removeToken('user-1', 'fcm-token-123'),
      ).thenAnswer((_) async {});

      final result = await repository.unregisterDeviceToken('user-1');

      expect(result, const Success<void>(null));
      verify(
        () => tokenDataSource.removeToken('user-1', 'fcm-token-123'),
      ).called(1);
    });

    test('does nothing when no token is present', () async {
      when(() => pushDataSource.getToken()).thenAnswer((_) async => null);

      final result = await repository.unregisterDeviceToken('user-1');

      expect(result, const Success<void>(null));
      verifyNever(() => tokenDataSource.removeToken(any(), any()));
    });

    test('maps FirebaseException to Failure', () async {
      when(
        () => pushDataSource.getToken(),
      ).thenAnswer((_) async => 'fcm-token-123');
      when(
        () => tokenDataSource.removeToken('user-1', 'fcm-token-123'),
      ).thenThrow(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      );

      final result = await repository.unregisterDeviceToken('user-1');

      expect(result, isA<Failure<void>>());
      expect((result as Failure<void>).failure, isA<PermissionFailure>());
    });
  });

  group('notification taps', () {
    test('getInitialLectureId extracts non-empty lectureId', () async {
      when(() => pushDataSource.getInitialMessageData()).thenAnswer(
        (_) async => <String, dynamic>{'lectureId': 'lec-42'},
      );

      final lectureId = await repository.getInitialLectureId();

      expect(lectureId, 'lec-42');
    });

    test('getInitialLectureId returns null when missing or empty', () async {
      when(() => pushDataSource.getInitialMessageData()).thenAnswer(
        (_) async => <String, dynamic>{'lectureId': '  '},
      );

      final lectureId = await repository.getInitialLectureId();

      expect(lectureId, isNull);
    });

    test('watchNotificationTaps filters out messages without lectureId', () async {
      final controller = StreamController<Map<String, dynamic>>();
      when(
        () => pushDataSource.onMessageOpenedAppData,
      ).thenAnswer((_) => controller.stream);

      final collected = <String>[];
      final sub = repository.watchNotificationTaps().listen(collected.add);

      controller.add(<String, dynamic>{'other': 'value'});
      controller.add(<String, dynamic>{'lectureId': 'lec-10'});
      controller.add(<String, dynamic>{'lectureId': ''});
      controller.add(<String, dynamic>{'lectureId': 'lec-20'});
      await Future<void>.delayed(Duration.zero);

      expect(collected, ['lec-10', 'lec-20']);

      await sub.cancel();
      await controller.close();
    });
  });
}
