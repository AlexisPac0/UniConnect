import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:uniconnect/core/dev/ui_gallery_page.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/router/app_routes.dart';
import 'package:uniconnect/core/session/app_session.dart';
import 'package:uniconnect/core/session/role_access_policy.dart';
import 'package:uniconnect/core/session/user_role.dart';
import 'package:uniconnect/core/widgets/placeholder_page.dart';
import 'package:uniconnect/core/widgets/splash_page.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/presentation/pages/attendance_session_page.dart';
import 'package:uniconnect/features/attendance/presentation/pages/live_attendance_page.dart';
import 'package:uniconnect/features/auth/presentation/pages/login_page.dart';
import 'package:uniconnect/features/courses/presentation/pages/courses_page.dart';
import 'package:uniconnect/features/home/presentation/pages/home_page.dart';
import 'package:uniconnect/features/profile/presentation/session/session_failure_messages.dart';
import 'package:uniconnect/features/settings/presentation/pages/settings_page.dart';
import 'package:uniconnect/features/timetable/presentation/pages/lecture_details_page.dart';
import 'package:uniconnect/features/timetable/presentation/pages/schedule_lecture_page.dart';
import 'package:uniconnect/features/timetable/presentation/pages/timetable_page.dart';

/// Builds the router of the app.
///
/// Screens that are not implemented yet use a [PlaceholderPage]; replace the
/// builder when the feature lands.
GoRouter createAppRouter(AppSession session) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: session,
    redirect: (_, state) => redirectForSession(session, state.uri.path),
    errorBuilder: (context, _) =>
        PlaceholderPage(title: context.l10n.commonPageNotFound),
    routes: [
      GoRoute(path: AppRoutes.root, redirect: (_, _) => AppRoutes.login),
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashPage()),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, _) => LoginPage(
          sessionErrorMessage: switch (session.error) {
            final error? => context.l10n.sessionFailureMessage(error),
            null => null,
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.studentHome,
        builder: (_, _) => const HomePage(role: UserRole.student),
      ),
      GoRoute(
        path: AppRoutes.professorHome,
        builder: (_, _) => const HomePage(role: UserRole.professor),
      ),
      GoRoute(
        path: AppRoutes.adminHome,
        builder: (_, _) => const HomePage(role: UserRole.admin),
      ),
      GoRoute(
        path: AppRoutes.timetable,
        builder: (context, _) => switch (session.state) {
          SessionSignedIn(role: UserRole.student, :final userId) =>
            TimetablePage(studentId: userId),
          SessionSignedIn(role: UserRole.professor, :final userId) =>
            TimetablePage.forUser(userId: userId, role: UserRole.professor),
          _ => PlaceholderPage(title: context.l10n.timetableTitle),
        },
      ),
      GoRoute(
        path: AppRoutes.lectureDetails,
        builder: (_, state) =>
            LectureDetailsPage(lectureId: state.pathParameters['lectureId']!),
      ),
      GoRoute(
        path: AppRoutes.scheduleLecture,
        builder: (_, _) => const ScheduleLecturePage(),
      ),
      GoRoute(
        path: AppRoutes.attendanceSession,
        builder: (_, _) => const AttendanceSessionPage(),
      ),
      GoRoute(
        path: AppRoutes.liveAttendance,
        // Without its session (restored or typed route), pick one first.
        redirect: (_, state) => state.extra is AttendanceSession
            ? null
            : AppRoutes.attendanceSession,
        builder: (_, state) =>
            LiveAttendancePage(session: state.extra! as AttendanceSession),
      ),
      GoRoute(
        path: AppRoutes.qrScan,
        builder: (context, _) =>
            PlaceholderPage(title: context.l10n.attendanceScanTitle),
      ),
      GoRoute(
        path: AppRoutes.attendanceDashboard,
        builder: (context, _) =>
            PlaceholderPage(title: context.l10n.attendanceDashboardTitle),
      ),
      GoRoute(
        path: AppRoutes.myAttendance,
        builder: (context, _) =>
            PlaceholderPage(title: context.l10n.myAttendanceTitle),
      ),
      GoRoute(path: AppRoutes.courses, builder: (_, _) => const CoursesPage()),
      GoRoute(
        path: AppRoutes.courseMembers,
        builder: (context, state) => PlaceholderPage(
          title: context.l10n.courseMembersTitle(
            state.pathParameters['courseId']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, _) => const SettingsPage(),
      ),
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.uiGallery,
          builder: (_, _) => const UiGalleryPage(),
        ),
    ],
  );
}

/// Redirect based on the [AppSession], kept as a pure function so it is easy
/// to unit test.
///
/// - loading: everything goes to the splash screen;
/// - signed out: everything goes to the login screen;
/// - signed in: splash, login, `/` and the home of another role go to the
///   user's home;
/// - signed in: a route whose feature is not allowed for the role (see
///   [RoleAccessPolicy]) goes to the user's home.
///
/// Returns `null` when no redirect is needed.
String? redirectForSession(
  AppSession session,
  String location, {
  RoleAccessPolicy policy = const RoleAccessPolicy(),
}) {
  final UserRole role;
  switch (session.state) {
    case SessionLoading():
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    case SessionSignedOut():
      return location == AppRoutes.login ? null : AppRoutes.login;
    case SessionSignedIn(role: final signedInRole):
      role = signedInRole;
  }

  final home = AppRoutes.homeFor(role);
  final isEntryPoint =
      location == AppRoutes.splash ||
      location == AppRoutes.login ||
      location == AppRoutes.root;
  final isOtherHome = AppRoutes.homes.contains(location) && location != home;
  if (isEntryPoint || isOtherHome) return home;

  final feature = AppRoutes.featureFor(location);
  if (feature != null && !policy.canAccess(role, feature)) return home;

  return null;
}
