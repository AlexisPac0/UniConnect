import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:timetable_list_view/timetable_list_view.dart';
import 'package:timetable_view_core/timetable_view_core.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/l10n/locale_controller.dart';
import 'package:uniconnect/core/router/app_router.dart';
import 'package:uniconnect/core/router/app_routes.dart';
import 'package:uniconnect/core/session/app_feature.dart';
import 'package:uniconnect/core/session/app_session.dart';
import 'package:uniconnect/core/session/role_access_policy.dart';
import 'package:uniconnect/core/session/user_role.dart';
import 'package:uniconnect/core/widgets/placeholder_page.dart';
import 'package:uniconnect/core/widgets/splash_page.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/entities/live_attendance.dart';
import 'package:uniconnect/features/attendance/presentation/cubit/attendance_session_cubit.dart';
import 'package:uniconnect/features/attendance/presentation/cubit/live_attendance_cubit.dart';
import 'package:uniconnect/features/attendance/presentation/pages/attendance_session_page.dart';
import 'package:uniconnect/features/attendance/presentation/pages/live_attendance_page.dart';
import 'package:uniconnect/features/auth/presentation/cubit/login_cubit.dart';
import 'package:uniconnect/features/auth/presentation/cubit/sign_out_cubit.dart';
import 'package:uniconnect/features/auth/presentation/pages/login_page.dart';
import 'package:uniconnect/features/courses/presentation/cubit/courses_cubit.dart';
import 'package:uniconnect/features/courses/presentation/pages/courses_page.dart';
import 'package:uniconnect/features/home/presentation/cubit/home_cubit.dart';
import 'package:uniconnect/features/home/presentation/pages/home_page.dart';
import 'package:uniconnect/features/profile/domain/failures/profile_failures.dart';
import 'package:uniconnect/features/settings/presentation/pages/settings_page.dart';
import 'package:uniconnect/features/timetable/presentation/cubit/lecture_details_cubit.dart';
import 'package:uniconnect/features/timetable/presentation/cubit/timetable_cubit.dart';
import 'package:uniconnect/features/timetable/presentation/pages/lecture_details_page.dart';
import 'package:uniconnect/features/timetable/presentation/pages/timetable_page.dart';
import 'package:uniconnect/l10n/app_localizations.dart';

import '../../features/attendance/fixtures.dart';
import '../../helpers/in_memory_locale_preference_store.dart';

class MockHomeCubit extends MockCubit<HomeState> implements HomeCubit {}

class MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

class MockSignOutCubit extends MockCubit<SignOutState>
    implements SignOutCubit {}

class MockCoursesCubit extends MockCubit<CoursesState>
    implements CoursesCubit {}

class MockTimetableCubit extends MockCubit<TimetableState>
    implements TimetableCubit {}

class MockAttendanceSessionCubit extends MockCubit<AttendanceSessionState>
    implements AttendanceSessionCubit {}

class MockLiveAttendanceCubit extends MockCubit<LiveAttendanceState>
    implements LiveAttendanceCubit {}

class MockLectureDetailsCubit extends MockCubit<LectureDetailsState>
    implements LectureDetailsCubit {}

AppSession signedInAs(UserRole role) {
  return AppSession(
    SessionSignedIn(userId: 'user-1', role: role, displayName: 'Test user'),
  );
}

AppSession signedOut() => AppSession(const SessionSignedOut());

void main() {
  group('AppRoutes.featureFor', () {
    final features = {
      AppRoutes.timetable: AppFeature.timetable,
      AppRoutes.lectureDetailsPath('42'): AppFeature.timetable,
      AppRoutes.scheduleLecture: AppFeature.lectureScheduling,
      AppRoutes.qrScan: AppFeature.attendanceCheckIn,
      AppRoutes.myAttendance: AppFeature.myAttendance,
      AppRoutes.attendanceSession: AppFeature.attendanceSession,
      AppRoutes.liveAttendance: AppFeature.attendanceSession,
      AppRoutes.attendanceDashboard: AppFeature.attendanceDashboard,
      AppRoutes.courses: AppFeature.courseManagement,
      AppRoutes.courseMembersPath('MOB-101'): AppFeature.courseManagement,
      AppRoutes.settings: AppFeature.settings,
    };
    features.forEach((path, feature) {
      test('$path belongs to ${feature.name}', () {
        expect(AppRoutes.featureFor(path), feature);
      });
    });

    test('every feature is reachable through a route', () {
      expect(features.values.toSet(), AppFeature.values.toSet());
    });

    test('splash, login, root, homes and unknown paths are not guarded', () {
      for (final path in [
        AppRoutes.splash,
        AppRoutes.login,
        AppRoutes.root,
        ...AppRoutes.homes,
        '/does-not-exist',
        '/timetables',
      ]) {
        expect(AppRoutes.featureFor(path), isNull, reason: path);
      }
    });
  });

  group('redirectForSession', () {
    test('loading: every route goes to the splash screen', () {
      final session = AppSession();

      for (final path in [
        AppRoutes.root,
        AppRoutes.login,
        AppRoutes.studentHome,
        AppRoutes.timetable,
        AppRoutes.courses,
        '/does-not-exist',
      ]) {
        expect(
          redirectForSession(session, path),
          AppRoutes.splash,
          reason: path,
        );
      }
      expect(redirectForSession(session, AppRoutes.splash), isNull);
    });

    test('signed out: every route goes to login', () {
      final session = signedOut();

      expect(redirectForSession(session, AppRoutes.root), AppRoutes.login);
      expect(redirectForSession(session, AppRoutes.splash), AppRoutes.login);
      expect(
        redirectForSession(session, AppRoutes.studentHome),
        AppRoutes.login,
      );
      expect(redirectForSession(session, AppRoutes.timetable), AppRoutes.login);
      expect(redirectForSession(session, AppRoutes.login), isNull);
    });

    for (final role in UserRole.values) {
      group('signed in as ${role.name}', () {
        final session = signedInAs(role);
        final home = AppRoutes.homeFor(role);

        test('splash, login and root go to the role home', () {
          expect(redirectForSession(session, AppRoutes.splash), home);
          expect(redirectForSession(session, AppRoutes.login), home);
          expect(redirectForSession(session, AppRoutes.root), home);
        });

        test('the role home is not redirected', () {
          expect(redirectForSession(session, home), isNull);
        });

        test('the homes of the other roles go to the role home', () {
          for (final other in AppRoutes.homes.difference({home})) {
            expect(redirectForSession(session, other), home);
          }
        });

        test('shared screens are not redirected', () {
          expect(redirectForSession(session, AppRoutes.timetable), isNull);
          expect(redirectForSession(session, AppRoutes.settings), isNull);
        });

        test('only the screens of the role features are open', () {
          const policy = RoleAccessPolicy();
          for (final path in [
            AppRoutes.timetable,
            AppRoutes.lectureDetailsPath('42'),
            AppRoutes.qrScan,
            AppRoutes.myAttendance,
            AppRoutes.attendanceSession,
            AppRoutes.liveAttendance,
            AppRoutes.attendanceDashboard,
            AppRoutes.courses,
            AppRoutes.courseMembersPath('MOB-101'),
            AppRoutes.settings,
          ]) {
            final allowed = policy.canAccess(role, AppRoutes.featureFor(path)!);
            expect(
              redirectForSession(session, path),
              allowed ? isNull : home,
              reason: path,
            );
          }
        });
      });
    }

    test('a student is sent home from professor and admin screens', () {
      final session = signedInAs(UserRole.student);

      expect(
        redirectForSession(session, AppRoutes.attendanceSession),
        AppRoutes.studentHome,
      );
      expect(
        redirectForSession(session, AppRoutes.courseMembersPath('MOB-101')),
        AppRoutes.studentHome,
      );
    });

    test('a professor cannot manage courses or scan a QR code', () {
      final session = signedInAs(UserRole.professor);

      expect(
        redirectForSession(session, AppRoutes.courses),
        AppRoutes.professorHome,
      );
      expect(
        redirectForSession(session, AppRoutes.qrScan),
        AppRoutes.professorHome,
      );
    });

    test('an admin cannot open an attendance session', () {
      final session = signedInAs(UserRole.admin);

      expect(
        redirectForSession(session, AppRoutes.attendanceSession),
        AppRoutes.adminHome,
      );
    });

    test('unknown paths are not redirected', () {
      expect(
        redirectForSession(signedInAs(UserRole.student), '/does-not-exist'),
        isNull,
      );
    });

    test('a signed-out error does not change the redirect', () {
      final session = AppSession(
        const SessionSignedOut(error: ProfileNotFoundFailure()),
      );

      expect(redirectForSession(session, AppRoutes.timetable), AppRoutes.login);
      expect(redirectForSession(session, AppRoutes.login), isNull);
    });
  });

  group('createAppRouter', () {
    late MockHomeCubit cubit;
    String? timetableStudentId;
    UserRole? timetableRole;
    late MockLectureDetailsCubit lectureDetailsCubit;

    setUpAll(() => registerFallbackValue(UserRole.student));

    setUp(() {
      cubit = MockHomeCubit();
      when(() => cubit.state).thenReturn(const HomeLoaded([]));
      when(() => cubit.load(any())).thenAnswer((_) async {});
      getIt.registerFactory<HomeCubit>(() => cubit);

      final loginCubit = MockLoginCubit();
      when(() => loginCubit.state).thenReturn(const LoginInitial());
      getIt.registerFactory<LoginCubit>(() => loginCubit);

      final signOutCubit = MockSignOutCubit();
      when(() => signOutCubit.state).thenReturn(const SignOutIdle());
      getIt.registerFactory<SignOutCubit>(() => signOutCubit);

      final coursesCubit = MockCoursesCubit();
      when(() => coursesCubit.state).thenReturn(const CoursesLoaded([]));
      when(coursesCubit.load).thenAnswer((_) async {});
      getIt
        ..registerFactory<CoursesCubit>(() => coursesCubit)
        ..registerSingleton(LocaleController(InMemoryLocalePreferenceStore()));

      final timetableCubit = MockTimetableCubit();
      final today = DateTime(2026, 12, 2);
      when(() => timetableCubit.state).thenReturn(
        TimetableLoaded(
          mode: TimetableMode.day,
          date: today,
          today: today,
          lectures: const [],
        ),
      );
      when(timetableCubit.load).thenAnswer((_) async {});
      getIt.registerSingleton(TimetableLayouts(const [ListTimetableLayout()]));
      getIt.registerFactoryParam<TimetableCubit, String, UserRole>((
        userId,
        role,
      ) {
        timetableStudentId = userId;
        timetableRole = role;
        return timetableCubit;
      });

      final lectureCubit = MockLectureDetailsCubit();
      when(() => lectureCubit.state).thenReturn(const LectureDetailsNotFound());
      when(() => lectureCubit.load(any())).thenAnswer((_) async {});
      getIt.registerFactory<LectureDetailsCubit>(() => lectureCubit);
      lectureDetailsCubit = lectureCubit;

      final attendanceSessionCubit = MockAttendanceSessionCubit();
      when(
        () => attendanceSessionCubit.state,
      ).thenReturn(const AttendanceSessionLectures(lectures: []));
      when(attendanceSessionCubit.load).thenAnswer((_) async {});
      getIt.registerFactory<AttendanceSessionCubit>(
        () => attendanceSessionCubit,
      );
    });

    tearDown(() => getIt.reset());

    Future<void> settle(WidgetTester tester, AppSession session) async {
      if (session.state is SessionLoading) {
        await tester.pump();
      } else {
        await tester.pumpAndSettle();
      }
    }

    /// The splash screen spins forever, so a loading session is only pumped
    /// once instead of settled.
    Future<GoRouter> pumpRouter(WidgetTester tester, AppSession session) async {
      final router = createAppRouter(session);
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      );
      await settle(tester, session);
      return router;
    }

    String currentPath(GoRouter router) =>
        router.routerDelegate.currentConfiguration.uri.path;

    Finder homeOf(UserRole role) =>
        find.byWidgetPredicate((w) => w is HomePage && w.role == role);

    for (final role in UserRole.values) {
      testWidgets('starts on the ${role.name} home', (tester) async {
        final router = await pumpRouter(tester, signedInAs(role));

        expect(currentPath(router), AppRoutes.homeFor(role));
        expect(homeOf(role), findsOneWidget);
      });
    }

    testWidgets('starts on the splash screen while loading', (tester) async {
      final router = await pumpRouter(tester, AppSession());

      expect(currentPath(router), AppRoutes.splash);
      expect(find.byType(SplashPage), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows the login screen when signed out', (tester) async {
      final router = await pumpRouter(tester, signedOut());

      expect(currentPath(router), AppRoutes.login);
      expect(find.byType(LoginPage), findsOneWidget);
    });

    testWidgets('passes the translated sign-out reason to the login screen', (
      tester,
    ) async {
      await pumpRouter(
        tester,
        AppSession(const SessionSignedOut(error: ProfileNotFoundFailure())),
      );

      expect(
        find.text(
          'Your user profile could not be found. '
          'Please contact an administrator.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a student cannot open the admin home', (tester) async {
      final router = await pumpRouter(tester, signedInAs(UserRole.student));

      router.go(AppRoutes.adminHome);
      await tester.pumpAndSettle();

      expect(currentPath(router), AppRoutes.studentHome);
      expect(homeOf(UserRole.student), findsOneWidget);
    });

    testWidgets('reacts to session changes', (tester) async {
      final session = AppSession();
      final router = await pumpRouter(tester, session);
      expect(currentPath(router), AppRoutes.splash);

      session.setSignedIn(
        userId: 'user-1',
        role: UserRole.admin,
        displayName: 'Test user',
      );
      await settle(tester, session);
      expect(currentPath(router), AppRoutes.adminHome);

      session.setLoading();
      await settle(tester, session);
      expect(currentPath(router), AppRoutes.splash);

      session.setSignedOut();
      await settle(tester, session);
      expect(currentPath(router), AppRoutes.login);

      session.setSignedIn(
        userId: 'user-2',
        role: UserRole.professor,
        displayName: 'Test user',
      );
      await settle(tester, session);
      expect(currentPath(router), AppRoutes.professorHome);
    });

    testWidgets('a professor opens the attendance session screen', (
      tester,
    ) async {
      final router = await pumpRouter(tester, signedInAs(UserRole.professor));
      router.go(AppRoutes.attendanceSession);
      await tester.pumpAndSettle();

      expect(find.byType(AttendanceSessionPage), findsOneWidget);
    });

    testWidgets('a professor opens the live attendance of a session', (
      tester,
    ) async {
      final liveCubit = MockLiveAttendanceCubit();
      when(() => liveCubit.state).thenReturn(
        const LiveAttendanceLoaded(attendance: LiveAttendance(entries: [])),
      );
      AttendanceSession? opened;
      getIt.registerFactoryParam<LiveAttendanceCubit, AttendanceSession, void>((
        session,
        _,
      ) {
        opened = session;
        return liveCubit;
      });
      final router = await pumpRouter(tester, signedInAs(UserRole.professor));

      router.go(AppRoutes.liveAttendance, extra: tOpenSession);
      await tester.pumpAndSettle();

      expect(find.byType(LiveAttendancePage), findsOneWidget);
      expect(opened, tOpenSession);
      verify(liveCubit.watch).called(1);
    });

    testWidgets('the live attendance without session goes to the sessions', (
      tester,
    ) async {
      final router = await pumpRouter(tester, signedInAs(UserRole.professor));

      router.go(AppRoutes.liveAttendance);
      await tester.pumpAndSettle();

      expect(currentPath(router), AppRoutes.attendanceSession);
    });

    testWidgets('a student cannot open the live attendance', (tester) async {
      final router = await pumpRouter(tester, signedInAs(UserRole.student));

      router.go(AppRoutes.liveAttendance, extra: tOpenSession);
      await tester.pumpAndSettle();

      expect(currentPath(router), AppRoutes.studentHome);
      expect(find.byType(LiveAttendancePage), findsNothing);
    });

    // Each placeholder is opened with a role allowed to see it.
    final placeholders = {
      AppRoutes.qrScan: ('Scan QR code', UserRole.student),
      AppRoutes.attendanceDashboard: (
        'Attendance dashboard',
        UserRole.professor,
      ),
      AppRoutes.myAttendance: ('My attendance', UserRole.student),
      AppRoutes.courseMembersPath('MOB-101'): (
        'Members of MOB-101',
        UserRole.admin,
      ),
    };
    placeholders.forEach((path, entry) {
      final (title, role) = entry;
      testWidgets('$path shows the "$title" placeholder', (tester) async {
        final router = await pumpRouter(tester, signedInAs(role));

        router.go(path);
        await tester.pumpAndSettle();

        expect(currentPath(router), path);
        expect(find.byType(PlaceholderPage), findsOneWidget);
        expect(find.widgetWithText(AppBar, title), findsOneWidget);
      });
    });

    testWidgets('every role opens the settings screen', (tester) async {
      for (final role in UserRole.values) {
        final router = await pumpRouter(tester, signedInAs(role));

        router.go(AppRoutes.settings);
        await tester.pumpAndSettle();

        expect(currentPath(router), AppRoutes.settings, reason: role.name);
        expect(find.byType(SettingsPage), findsOneWidget, reason: role.name);
      }
    });

    testWidgets('a student opens their own timetable', (tester) async {
      final router = await pumpRouter(tester, signedInAs(UserRole.student));

      router.go(AppRoutes.timetable);
      await tester.pumpAndSettle();

      expect(currentPath(router), AppRoutes.timetable);
      expect(find.byType(TimetablePage), findsOneWidget);
      expect(find.byType(PlaceholderPage), findsNothing);
      expect(timetableStudentId, 'user-1');
      expect(timetableRole, UserRole.student);
    });

    testWidgets('a professor opens their own timetable', (tester) async {
      final router = await pumpRouter(tester, signedInAs(UserRole.professor));

      router.go(AppRoutes.timetable);
      await tester.pumpAndSettle();

      expect(currentPath(router), AppRoutes.timetable);
      expect(find.byType(TimetablePage), findsOneWidget);
      expect(timetableStudentId, 'user-1');
      expect(timetableRole, UserRole.professor);
    });

    testWidgets('an admin still sees the timetable placeholder', (
      tester,
    ) async {
      final router = await pumpRouter(tester, signedInAs(UserRole.admin));

      router.go(AppRoutes.timetable);
      await tester.pumpAndSettle();

      expect(find.byType(TimetablePage), findsNothing);
      expect(find.widgetWithText(AppBar, 'Timetable'), findsOneWidget);
    });

    for (final role in UserRole.values) {
      testWidgets('a ${role.name} opens the details of a lecture', (
        tester,
      ) async {
        final router = await pumpRouter(tester, signedInAs(role));

        router.go(AppRoutes.lectureDetailsPath('42'));
        await tester.pumpAndSettle();

        expect(currentPath(router), AppRoutes.lectureDetailsPath('42'));
        expect(find.byType(LectureDetailsPage), findsOneWidget);
        verify(() => lectureDetailsCubit.load('42')).called(1);
      });
    }

    testWidgets('an admin opens the course management screen', (tester) async {
      final router = await pumpRouter(tester, signedInAs(UserRole.admin));

      router.go(AppRoutes.courses);
      await tester.pumpAndSettle();

      expect(currentPath(router), AppRoutes.courses);
      expect(find.byType(CoursesPage), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'Courses'), findsOneWidget);
    });

    testWidgets('a student cannot open the courses screen', (tester) async {
      final router = await pumpRouter(tester, signedInAs(UserRole.student));

      router.go(AppRoutes.courses);
      await tester.pumpAndSettle();

      expect(currentPath(router), AppRoutes.studentHome);
      expect(find.widgetWithText(AppBar, 'Courses'), findsNothing);
    });

    testWidgets('unknown routes show "Page not found"', (tester) async {
      final router = await pumpRouter(tester, signedInAs(UserRole.student));

      router.go('/does-not-exist');
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Page not found'), findsOneWidget);
    });
  });
}
