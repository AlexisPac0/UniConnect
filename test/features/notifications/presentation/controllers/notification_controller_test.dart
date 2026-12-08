import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/router/app_routes.dart';
import 'package:uniconnect/core/session/app_session.dart';
import 'package:uniconnect/core/session/user_role.dart';
import 'package:uniconnect/features/notifications/domain/usecases/get_initial_lecture_notification.dart';
import 'package:uniconnect/features/notifications/domain/usecases/register_fcm_token.dart';
import 'package:uniconnect/features/notifications/domain/usecases/save_fcm_token.dart';
import 'package:uniconnect/features/notifications/domain/usecases/watch_fcm_token_refresh.dart';
import 'package:uniconnect/features/notifications/domain/usecases/watch_lecture_notification_taps.dart';
import 'package:uniconnect/features/notifications/presentation/controllers/notification_controller.dart';

class MockGoRouter extends Mock implements GoRouter {}

class MockRegisterFcmToken extends Mock implements RegisterFcmToken {}

class MockSaveFcmToken extends Mock implements SaveFcmToken {}

class MockWatchFcmTokenRefresh extends Mock implements WatchFcmTokenRefresh {}

class MockGetInitialLectureNotification extends Mock
    implements GetInitialLectureNotification {}

class MockWatchLectureNotificationTaps extends Mock
    implements WatchLectureNotificationTaps {}

void main() {
  late AppSession session;
  late MockGoRouter router;
  late MockRegisterFcmToken registerFcmToken;
  late MockSaveFcmToken saveFcmToken;
  late MockWatchFcmTokenRefresh watchFcmTokenRefresh;
  late MockGetInitialLectureNotification getInitialLectureNotification;
  late MockWatchLectureNotificationTaps watchLectureNotificationTaps;
  late StreamController<String> tokenRefreshStream;
  late StreamController<String> tapStream;
  late NotificationController controller;

  setUpAll(() {
    registerFallbackValue(
      const SaveFcmTokenParams(userId: 'fallback', token: 'fallback'),
    );
  });

  setUp(() {
    session = AppSession();
    router = MockGoRouter();
    registerFcmToken = MockRegisterFcmToken();
    saveFcmToken = MockSaveFcmToken();
    watchFcmTokenRefresh = MockWatchFcmTokenRefresh();
    getInitialLectureNotification = MockGetInitialLectureNotification();
    watchLectureNotificationTaps = MockWatchLectureNotificationTaps();
    tokenRefreshStream = StreamController<String>.broadcast();
    tapStream = StreamController<String>.broadcast();

    when(
      () => registerFcmToken(any()),
    ).thenAnswer((_) async => const Success<String?>('tok-1'));
    when(
      () => saveFcmToken(any()),
    ).thenAnswer((_) async => const Success<void>(null));
    when(
      () => watchFcmTokenRefresh(),
    ).thenAnswer((_) => tokenRefreshStream.stream);
    when(() => getInitialLectureNotification()).thenAnswer((_) async => null);
    when(
      () => watchLectureNotificationTaps(),
    ).thenAnswer((_) => tapStream.stream);
    when(() => router.go(any())).thenReturn(null);

    controller = NotificationController(
      session: session,
      router: router,
      registerFcmToken: registerFcmToken,
      saveFcmToken: saveFcmToken,
      watchFcmTokenRefresh: watchFcmTokenRefresh,
      getInitialLectureNotification: getInitialLectureNotification,
      watchLectureNotificationTaps: watchLectureNotificationTaps,
    );
  });

  tearDown(() async {
    controller.dispose();
    await tokenRefreshStream.close();
    await tapStream.close();
    session.dispose();
  });

  Future<void> flush() => Future<void>.delayed(Duration.zero);

  test('registers FCM token when user signs in and saves refreshed tokens', () async {
    controller.start();
    await flush();

    verifyNever(() => registerFcmToken(any()));

    session.setSignedIn(
      userId: 'student-1',
      role: UserRole.student,
      displayName: 'Louis Tournant',
    );
    await flush();

    verify(() => registerFcmToken('student-1')).called(1);

    tokenRefreshStream.add('tok-refreshed');
    await flush();

    verify(
      () => saveFcmToken(
        const SaveFcmTokenParams(userId: 'student-1', token: 'tok-refreshed'),
      ),
    ).called(1);
  });

  test('navigates immediately when notification is tapped while signed in', () async {
    session.setSignedIn(
      userId: 'student-1',
      role: UserRole.student,
      displayName: 'Louis Tournant',
    );
    controller.start();
    await flush();

    tapStream.add('lec-42');
    await flush();

    verify(() => router.go(AppRoutes.lectureDetailsPath('lec-42'))).called(1);
  });

  test('defers initial notification navigation until session is signed in', () async {
    when(
      () => getInitialLectureNotification(),
    ).thenAnswer((_) async => 'lec-99');

    controller.start();
    await flush();

    verifyNever(() => router.go(any()));

    session.setSignedIn(
      userId: 'student-1',
      role: UserRole.student,
      displayName: 'Louis Tournant',
    );
    await flush();

    verify(() => router.go(AppRoutes.lectureDetailsPath('lec-99'))).called(1);
  });
}
