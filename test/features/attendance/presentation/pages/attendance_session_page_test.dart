import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/router/app_routes.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/attendance/domain/failures/attendance_failures.dart';
import 'package:uniconnect/features/attendance/presentation/cubit/attendance_session_cubit.dart';
import 'package:uniconnect/features/attendance/presentation/pages/attendance_session_page.dart';
import 'package:uniconnect/features/timetable/presentation/widgets/lecture_card.dart';
import 'package:uniconnect/l10n/app_localizations.dart';

import '../../../../helpers/pump_themed.dart';
import '../../fixtures.dart';

class MockAttendanceSessionCubit extends MockCubit<AttendanceSessionState>
    implements AttendanceSessionCubit {}

void main() {
  late MockAttendanceSessionCubit cubit;

  setUp(() {
    cubit = MockAttendanceSessionCubit();
    when(cubit.load).thenAnswer((_) async {});
    when(cubit.close).thenAnswer((_) async {});
    when(cubit.closeSession).thenAnswer((_) async {});
    when(cubit.backToLectures).thenAnswer((_) async {});
    when(() => cubit.open(tLecture)).thenAnswer((_) async {});
  });

  tearDown(() => getIt.reset());

  Future<void> pumpView(
    WidgetTester tester,
    AttendanceSessionState state,
  ) async {
    when(() => cubit.state).thenReturn(state);
    await pumpThemed(
      tester,
      BlocProvider<AttendanceSessionCubit>.value(
        value: cubit,
        child: const AttendanceSessionView(),
      ),
    );
  }

  testWidgets('shows a loader while loading', (tester) async {
    await pumpView(tester, const AttendanceSessionLoading());

    expect(find.byType(AppLoader), findsOneWidget);
  });

  testWidgets('shows the load error and retries', (tester) async {
    await pumpView(
      tester,
      const AttendanceSessionLoadFailure(UnexpectedFailure()),
    );

    expect(
      find.text('Could not load your lectures. Please try again.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Retry'));

    verify(cubit.load).called(1);
  });

  testWidgets('explains when there is no lecture today', (tester) async {
    await pumpView(tester, const AttendanceSessionLectures(lectures: []));

    expect(find.text('No lecture today'), findsOneWidget);
  });

  testWidgets('opens the session of the lecture tapped', (tester) async {
    await pumpView(tester, AttendanceSessionLectures(lectures: [tLecture]));

    expect(
      find.text('Choose the lecture to take attendance for.'),
      findsOneWidget,
    );

    await tester.tap(find.byType(LectureCard));

    verify(() => cubit.open(tLecture)).called(1);
  });

  testWidgets('shows progress and ignores taps while opening', (tester) async {
    await pumpView(
      tester,
      AttendanceSessionLectures(lectures: [tLecture], opening: tLecture),
    );

    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await tester.tap(find.byType(LectureCard));

    verifyNever(() => cubit.open(tLecture));
  });

  testWidgets('shows why the session could not be opened', (tester) async {
    await pumpView(
      tester,
      AttendanceSessionLectures(
        lectures: [tLecture],
        failure: const CancelledLectureFailure(),
      ),
    );

    expect(find.text('This lecture is cancelled.'), findsOneWidget);
  });

  testWidgets('shows the open session', (tester) async {
    await pumpView(
      tester,
      AttendanceSessionOpen(session: tOpenSession, lecture: tLecture),
    );

    expect(find.text('Attendance is open'), findsOneWidget);
    expect(find.text('CS302 - Mobile Application Development'), findsOneWidget);
    expect(find.textContaining('Opened at'), findsOneWidget);
  });

  for (final (name, state) in [
    ('open', AttendanceSessionOpen(session: tOpenSession, lecture: tLecture)),
    (
      'closed',
      AttendanceSessionClosed(session: tClosedSession, lecture: tLecture),
    ),
  ]) {
    testWidgets('opens the live attendance of the $name session', (
      tester,
    ) async {
      when(() => cubit.state).thenReturn(state);
      Object? extra;
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => BlocProvider<AttendanceSessionCubit>.value(
              value: cubit,
              child: const AttendanceSessionView(),
            ),
          ),
          GoRoute(
            path: AppRoutes.liveAttendance,
            builder: (_, state) {
              extra = state.extra;
              return const SizedBox();
            },
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('View attendance'));
      await tester.pumpAndSettle();

      expect(extra, name == 'open' ? tOpenSession : tClosedSession);
    });
  }

  testWidgets('closes the session after confirmation', (tester) async {
    await pumpView(
      tester,
      AttendanceSessionOpen(session: tOpenSession, lecture: tLecture),
    );

    await tester.tap(find.text('Close session'));
    await tester.pumpAndSettle();

    expect(find.text('Close the session?'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    verify(cubit.closeSession).called(1);
  });

  testWidgets('keeps the session open when the dialog is cancelled', (
    tester,
  ) async {
    await pumpView(
      tester,
      AttendanceSessionOpen(session: tOpenSession, lecture: tLecture),
    );

    await tester.tap(find.text('Close session'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    verifyNever(cubit.closeSession);
  });

  testWidgets('shows why the session could not be closed', (tester) async {
    await pumpView(
      tester,
      AttendanceSessionOpen(
        session: tOpenSession,
        lecture: tLecture,
        failure: const UnexpectedFailure(),
      ),
    );

    expect(
      find.text('Could not close the session. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('goes back to the lectures once the session is closed', (
    tester,
  ) async {
    await pumpView(
      tester,
      AttendanceSessionClosed(session: tClosedSession, lecture: tLecture),
    );

    expect(find.text('Session closed'), findsOneWidget);

    await tester.tap(find.text('Back to my lectures'));

    verify(cubit.backToLectures).called(1);
  });

  testWidgets('AttendanceSessionPage gets its cubit from get_it and loads', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(const AttendanceSessionLoading());
    getIt.registerFactory<AttendanceSessionCubit>(() => cubit);

    await pumpThemed(tester, const AttendanceSessionPage());

    expect(find.byType(AttendanceSessionView), findsOneWidget);
    verify(cubit.load).called(1);
  });
}
