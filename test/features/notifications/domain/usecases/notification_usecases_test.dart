import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/notifications/domain/repositories/notification_repository.dart';
import 'package:uniconnect/features/notifications/domain/usecases/get_initial_lecture_notification.dart';
import 'package:uniconnect/features/notifications/domain/usecases/register_fcm_token.dart';
import 'package:uniconnect/features/notifications/domain/usecases/save_fcm_token.dart';
import 'package:uniconnect/features/notifications/domain/usecases/unregister_fcm_token.dart';
import 'package:uniconnect/features/notifications/domain/usecases/watch_fcm_token_refresh.dart';
import 'package:uniconnect/features/notifications/domain/usecases/watch_lecture_notification_taps.dart';

class MockNotificationRepository extends Mock
    implements NotificationRepository {}

void main() {
  late MockNotificationRepository repository;

  setUp(() {
    repository = MockNotificationRepository();
  });

  test('RegisterFcmToken delegates to repository', () async {
    when(
      () => repository.registerDeviceToken('user-1'),
    ).thenAnswer((_) async => const Success<String?>('tok-1'));

    final useCase = RegisterFcmToken(repository);
    final result = await useCase('user-1');

    expect(result, const Success<String?>('tok-1'));
    verify(() => repository.registerDeviceToken('user-1')).called(1);
  });

  test('SaveFcmToken delegates to repository', () async {
    when(
      () => repository.saveDeviceToken(userId: 'user-1', token: 'tok-2'),
    ).thenAnswer((_) async => const Success<void>(null));

    final useCase = SaveFcmToken(repository);
    final result = await useCase(
      const SaveFcmTokenParams(userId: 'user-1', token: 'tok-2'),
    );

    expect(result, const Success<void>(null));
    verify(
      () => repository.saveDeviceToken(userId: 'user-1', token: 'tok-2'),
    ).called(1);
  });

  test('UnregisterFcmToken delegates to repository', () async {
    when(
      () => repository.unregisterDeviceToken('user-1'),
    ).thenAnswer((_) async => const Success<void>(null));

    final useCase = UnregisterFcmToken(repository);
    final result = await useCase('user-1');

    expect(result, const Success<void>(null));
    verify(() => repository.unregisterDeviceToken('user-1')).called(1);
  });

  test('WatchFcmTokenRefresh forwards token stream', () async {
    final controller = StreamController<String>();
    when(
      () => repository.watchTokenRefresh(),
    ).thenAnswer((_) => controller.stream);

    final useCase = WatchFcmTokenRefresh(repository);
    final tokens = <String>[];
    final sub = useCase().listen(tokens.add);

    controller.add('tok-new');
    await Future<void>.delayed(Duration.zero);

    expect(tokens, ['tok-new']);
    await sub.cancel();
    await controller.close();
  });

  test('GetInitialLectureNotification delegates to repository', () async {
    when(
      () => repository.getInitialLectureId(),
    ).thenAnswer((_) async => 'lec-1');

    final useCase = GetInitialLectureNotification(repository);
    expect(await useCase(), 'lec-1');
  });

  test('WatchLectureNotificationTaps forwards tap stream', () async {
    final controller = StreamController<String>();
    when(
      () => repository.watchNotificationTaps(),
    ).thenAnswer((_) => controller.stream);

    final useCase = WatchLectureNotificationTaps(repository);
    final taps = <String>[];
    final sub = useCase().listen(taps.add);

    controller.add('lec-7');
    await Future<void>.delayed(Duration.zero);

    expect(taps, ['lec-7']);
    await sub.cancel();
    await controller.close();
  });
}
