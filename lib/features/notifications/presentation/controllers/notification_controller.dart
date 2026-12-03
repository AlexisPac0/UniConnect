import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:uniconnect/core/router/app_routes.dart';
import 'package:uniconnect/core/session/app_session.dart';
import 'package:uniconnect/features/notifications/domain/usecases/get_initial_lecture_notification.dart';
import 'package:uniconnect/features/notifications/domain/usecases/register_fcm_token.dart';
import 'package:uniconnect/features/notifications/domain/usecases/save_fcm_token.dart';
import 'package:uniconnect/features/notifications/domain/usecases/watch_fcm_token_refresh.dart';
import 'package:uniconnect/features/notifications/domain/usecases/watch_lecture_notification_taps.dart';

/// Coordinates FCM device token registration and deep-linking to lecture
/// details when a student taps a push notification.
///
/// - When [AppSession] becomes [SessionSignedIn], registers the current FCM
///   token and subscribes to token refreshes for that user.
/// - When a notification containing a `lectureId` is tapped (at launch or
///   while running), navigates to [AppRoutes.lectureDetailsPath]. If the
///   session is still loading at launch, navigation is deferred until sign-in
///   completes.
class NotificationController {
  NotificationController({
    required AppSession session,
    required GoRouter router,
    required RegisterFcmToken registerFcmToken,
    required SaveFcmToken saveFcmToken,
    required WatchFcmTokenRefresh watchFcmTokenRefresh,
    required GetInitialLectureNotification getInitialLectureNotification,
    required WatchLectureNotificationTaps watchLectureNotificationTaps,
  }) : _session = session,
       _router = router,
       _registerFcmToken = registerFcmToken,
       _saveFcmToken = saveFcmToken,
       _watchFcmTokenRefresh = watchFcmTokenRefresh,
       _getInitialLectureNotification = getInitialLectureNotification,
       _watchLectureNotificationTaps = watchLectureNotificationTaps;

  final AppSession _session;
  final GoRouter _router;
  final RegisterFcmToken _registerFcmToken;
  final SaveFcmToken _saveFcmToken;
  final WatchFcmTokenRefresh _watchFcmTokenRefresh;
  final GetInitialLectureNotification _getInitialLectureNotification;
  final WatchLectureNotificationTaps _watchLectureNotificationTaps;

  bool _started = false;
  String? _registeredUserId;
  String? _pendingLectureId;
  StreamSubscription<String>? _tapSubscription;
  StreamSubscription<String>? _tokenRefreshSubscription;

  /// Starts listening to session changes and notification taps. Calling it
  /// again while started does nothing.
  void start() {
    if (_started) return;
    _started = true;

    _session.addListener(_onSessionChanged);
    _tapSubscription = _watchLectureNotificationTaps().listen(
      _handleLectureTap,
    );
    unawaited(_checkInitialNotification());
    _onSessionChanged();
  }

  /// Stops all listeners and subscriptions.
  void dispose() {
    if (!_started) return;
    _started = false;
    _registeredUserId = null;
    _pendingLectureId = null;
    _session.removeListener(_onSessionChanged);
    unawaited(_tapSubscription?.cancel());
    _tapSubscription = null;
    unawaited(_tokenRefreshSubscription?.cancel());
    _tokenRefreshSubscription = null;
  }

  Future<void> _checkInitialNotification() async {
    final lectureId = await _getInitialLectureNotification();
    if (!_started || lectureId == null || lectureId.isEmpty) return;
    _handleLectureTap(lectureId);
  }

  void _onSessionChanged() {
    switch (_session.state) {
      case SessionLoading():
        return;
      case SessionSignedOut():
        _registeredUserId = null;
        unawaited(_tokenRefreshSubscription?.cancel());
        _tokenRefreshSubscription = null;
      case SessionSignedIn(:final userId):
        if (_registeredUserId != userId) {
          _registeredUserId = userId;
          unawaited(_registerAndSubscribeToken(userId));
        }
        final pending = _pendingLectureId;
        if (pending != null) {
          _pendingLectureId = null;
          _navigateToLecture(pending);
        }
    }
  }

  Future<void> _registerAndSubscribeToken(String userId) async {
    await _tokenRefreshSubscription?.cancel();
    if (!_started || _registeredUserId != userId) return;

    _tokenRefreshSubscription = _watchFcmTokenRefresh().listen((token) {
      if (_registeredUserId == userId) {
        unawaited(
          _saveFcmToken(SaveFcmTokenParams(userId: userId, token: token)),
        );
      }
    });

    await _registerFcmToken(userId);
  }

  void _handleLectureTap(String lectureId) {
    if (lectureId.trim().isEmpty) return;
    if (_session.isSignedIn) {
      _navigateToLecture(lectureId);
    } else {
      _pendingLectureId = lectureId;
    }
  }

  void _navigateToLecture(String lectureId) {
    _router.go(AppRoutes.lectureDetailsPath(lectureId));
  }
}
