import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:timetable_grid_view/timetable_grid_view.dart';
import 'package:timetable_list_view/timetable_list_view.dart';
import 'package:timetable_view_core/timetable_view_core.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/router/app_routes.dart';
import 'package:uniconnect/core/session/user_role.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/presentation/cubit/timetable_cubit.dart';
import 'package:uniconnect/features/timetable/presentation/pages/timetable_page.dart';
import 'package:uniconnect/features/timetable/presentation/widgets/lecture_card.dart';
import 'package:uniconnect/features/timetable/presentation/widgets/lecture_status_badge.dart';
import 'package:uniconnect/l10n/app_localizations.dart';

import '../../fixtures.dart';

class MockTimetableCubit extends MockCubit<TimetableState>
    implements TimetableCubit {}

void main() {
  late MockTimetableCubit cubit;

  final layouts = TimetableLayouts(const [ListTimetableLayout()]);
  final bothLayouts = TimetableLayouts(const [
    ListTimetableLayout(),
    GridTimetableLayout(),
  ]);

  final wednesday = DateTime(2026, 12, 2);

  setUpAll(() => registerFallbackValue(TimetableMode.day));

  setUp(() {
    cubit = MockTimetableCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
    when(() => cubit.refresh()).thenAnswer((_) async {});
    when(() => cubit.setMode(any())).thenAnswer((_) async {});
    when(() => cubit.previous()).thenAnswer((_) async {});
    when(() => cubit.next()).thenAnswer((_) async {});
    when(() => cubit.goToToday()).thenAnswer((_) async {});
  });

  tearDown(() => getIt.reset());

  TimetableLoaded loaded(
    TimetableMode mode,
    List<Lecture> lectures, {
    DateTime? date,
  }) {
    return TimetableLoaded(
      mode: mode,
      date: date ?? wednesday,
      today: wednesday,
      lectures: lectures,
    );
  }

  Future<void> pumpView(
    WidgetTester tester,
    TimetableState state, {
    bool use24HourFormat = false,
    Locale locale = const Locale('en'),
    UserRole role = UserRole.student,
    TimetableLayouts? views,
  }) async {
    when(() => cubit.state).thenReturn(state);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(alwaysUse24HourFormat: use24HourFormat),
          child: child!,
        ),
        home: BlocProvider<TimetableCubit>.value(
          value: cubit,
          child: TimetableView(role: role, layouts: views ?? layouts),
        ),
      ),
    );
  }

  group('states', () {
    testWidgets('is translated in Croatian', (tester) async {
      await pumpView(
        tester,
        TimetableLoaded(
          mode: TimetableMode.day,
          date: wednesday,
          today: wednesday,
          lectures: const [],
        ),
        locale: const Locale('hr'),
      );

      expect(find.text('Raspored'), findsOneWidget);
      expect(find.text('Dan'), findsOneWidget);
      expect(find.text('Tjedan'), findsOneWidget);
      expect(find.textContaining('Danas · '), findsOneWidget);
      expect(find.text('Nema predavanja ovaj dan'), findsOneWidget);
    });

    testWidgets('shows a loader, with the period selector', (tester) async {
      await pumpView(
        tester,
        TimetableLoading(
          mode: TimetableMode.day,
          date: wednesday,
          today: wednesday,
        ),
      );

      expect(find.byType(AppLoader), findsOneWidget);
      expect(find.text('Day'), findsOneWidget);
      expect(find.text('Week'), findsOneWidget);
      expect(find.text('Today · Wed, Dec 2'), findsOneWidget);
    });

    testWidgets('an error can be retried', (tester) async {
      await pumpView(
        tester,
        TimetableLoadError(
          mode: TimetableMode.day,
          date: wednesday,
          today: wednesday,
          failure: const NetworkFailure(),
        ),
      );

      expect(find.byType(ErrorState), findsOneWidget);
      expect(
        find.text('Please check your internet connection and try again.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Retry'));

      verify(() => cubit.load()).called(1);
    });

    testWidgets('shows an empty day', (tester) async {
      await pumpView(tester, loaded(TimetableMode.day, []));

      expect(find.text('No lectures this day'), findsOneWidget);
    });

    testWidgets('shows an empty week', (tester) async {
      await pumpView(tester, loaded(TimetableMode.week, []));

      expect(find.text('No lectures this week'), findsOneWidget);
    });
  });

  group('offline', () {
    TimetableLoaded offline({
      required List<Lecture> lectures,
      DateTime? lastSyncedAt,
    }) {
      return TimetableLoaded(
        mode: TimetableMode.day,
        date: wednesday,
        today: wednesday,
        lectures: lectures,
        isOffline: true,
        lastSyncedAt: lastSyncedAt,
      );
    }

    final yesterday = DateTime(2026, 12, 1, 18, 30);

    testWidgets('a banner gives the date of the cached lectures', (
      tester,
    ) async {
      await pumpView(
        tester,
        offline(lectures: [tMobileLecture], lastSyncedAt: yesterday),
      );

      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      expect(
        find.text(
          'Offline – timetable from Tue, Dec 1, 6:30 PM. '
          'It may be out of date.',
        ),
        findsOneWidget,
      );
      expect(find.byType(LectureCard), findsOneWidget);
    });

    testWidgets('a synchronised day without lecture has the banner too', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await pumpView(tester, offline(lectures: [], lastSyncedAt: yesterday));

      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      expect(find.text('No lectures this day'), findsOneWidget);
      expect(find.byType(ErrorState), findsNothing);
    });

    testWidgets('the banner has no date when it is unknown', (tester) async {
      await pumpView(tester, offline(lectures: [tMobileLecture]));

      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      expect(
        find.text('Offline – this timetable may be out of date.'),
        findsOneWidget,
      );
    });

    testWidgets('the banner is translated in Croatian', (tester) async {
      await pumpView(
        tester,
        offline(lectures: [tMobileLecture], lastSyncedAt: yesterday),
        locale: const Locale('hr'),
      );

      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      expect(
        find.text(
          'Izvan mreže – raspored od uto, 1. pro, 18:30. '
          'Možda nije ažuran.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('the Croatian banner has no date when it is unknown', (
      tester,
    ) async {
      await pumpView(
        tester,
        offline(lectures: [tMobileLecture]),
        locale: const Locale('hr'),
      );

      expect(
        find.text('Izvan mreže – raspored možda nije ažuran.'),
        findsOneWidget,
      );
    });

    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('there is no banner online ($locale)', (tester) async {
        await pumpView(
          tester,
          TimetableLoaded(
            mode: TimetableMode.day,
            date: wednesday,
            today: wednesday,
            lectures: [tMobileLecture],
            lastSyncedAt: yesterday,
          ),
          locale: locale,
        );

        expect(find.byType(LectureCard), findsOneWidget);
        expect(find.byIcon(Icons.cloud_off), findsNothing);
      });
    }

    testWidgets('the banner wraps on a narrow screen with large text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await pumpView(
        tester,
        offline(lectures: [tMobileLecture], lastSyncedAt: yesterday),
      );

      final banner = find.textContaining('Offline');
      expect(tester.getRect(banner).right, lessThanOrEqualTo(320));
    });
  });

  group('day view', () {
    testWidgets('lists the time, course, code and room of each lecture', (
      tester,
    ) async {
      await pumpView(
        tester,
        loaded(TimetableMode.day, [tMobileLecture, tMovedLecture]),
      );

      expect(find.byType(LectureCard), findsNWidgets(2));
      expect(find.text('9:00 AM – 10:30 AM'), findsOneWidget);
      expect(find.text('Mobile Application Development'), findsOneWidget);
      expect(find.text('CS302'), findsOneWidget);
      expect(find.text('Lab B2'), findsOneWidget);
      expect(find.text('Linear Algebra'), findsOneWidget);
      expect(find.text('Amphi Turing'), findsOneWidget);
    });

    testWidgets('follows the 24-hour setting of the device', (tester) async {
      await pumpView(
        tester,
        loaded(TimetableMode.day, [tMobileLecture]),
        use24HourFormat: true,
      );

      expect(find.text('09:00 – 10:30'), findsOneWidget);
    });

    testWidgets('only moved and cancelled lectures have a badge', (
      tester,
    ) async {
      await pumpView(
        tester,
        loaded(TimetableMode.day, [
          tMobileLecture,
          tMovedLecture,
          tCancelledLecture,
        ]),
      );

      expect(find.byType(LectureStatusBadge), findsNWidgets(2));
      expect(find.text('Moved'), findsOneWidget);
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.text('Scheduled'), findsNothing);
    });

    testWidgets('a cancelled lecture has its time struck through', (
      tester,
    ) async {
      await pumpView(tester, loaded(TimetableMode.day, [tCancelledLecture]));

      final time = tester.widget<Text>(find.text('9:00 AM – 10:30 AM'));
      expect(time.style?.decoration, TextDecoration.lineThrough);
    });

    testWidgets('names another day by its date', (tester) async {
      await pumpView(
        tester,
        loaded(TimetableMode.day, [], date: DateTime(2026, 12, 3)),
      );

      expect(find.text('Thu, Dec 3'), findsOneWidget);
    });
  });

  group('week view', () {
    testWidgets('shows the period and groups the lectures by day', (
      tester,
    ) async {
      await pumpView(
        tester,
        loaded(TimetableMode.week, [
          tMobileLecture,
          tMovedLecture,
          tCancelledLecture,
        ]),
      );

      expect(find.text('Nov 30 – Dec 6'), findsOneWidget);
      final today = find.text('Today · Wed, Dec 2');
      final friday = find.text('Fri, Dec 4');
      expect(today, findsOneWidget);
      expect(friday, findsOneWidget);

      double top(Finder finder) => tester.getTopLeft(finder).dy;
      expect(top(today), lessThan(top(find.text('Linear Algebra'))));
      expect(
        top(find.text('Linear Algebra')),
        lessThan(top(friday)),
        reason: 'Wednesday lectures come before the Friday header',
      );
    });
  });

  group('actions', () {
    testWidgets('the selector switches to the week view', (tester) async {
      await pumpView(tester, loaded(TimetableMode.day, []));

      await tester.tap(find.text('Week'));

      verify(() => cubit.setMode(TimetableMode.week)).called(1);
    });

    testWidgets('the selector switches back to the day view', (tester) async {
      await pumpView(tester, loaded(TimetableMode.week, []));

      await tester.tap(find.text('Day'));

      verify(() => cubit.setMode(TimetableMode.day)).called(1);
    });

    testWidgets('the arrows move by day, the app bar goes to today', (
      tester,
    ) async {
      await pumpView(tester, loaded(TimetableMode.day, []));

      await tester.tap(find.byTooltip('Previous day'));
      await tester.tap(find.byTooltip('Next day'));
      await tester.tap(find.byTooltip('Today'));

      verify(() => cubit.previous()).called(1);
      verify(() => cubit.next()).called(1);
      verify(() => cubit.goToToday()).called(1);
    });

    testWidgets('the arrows move by week in the week view', (tester) async {
      await pumpView(tester, loaded(TimetableMode.week, []));

      expect(find.byTooltip('Previous week'), findsOneWidget);
      expect(find.byTooltip('Next week'), findsOneWidget);
    });

    testWidgets('pulling down refreshes the lectures', (tester) async {
      await pumpView(tester, loaded(TimetableMode.day, [tMobileLecture]));

      await tester.fling(find.byType(LectureCard), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();

      verify(() => cubit.refresh()).called(1);
    });

    testWidgets('pulling down also refreshes an empty period', (tester) async {
      await pumpView(tester, loaded(TimetableMode.week, []));

      await tester.fling(
        find.text('No lectures this week'),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();

      verify(() => cubit.refresh()).called(1);
    });
  });

  testWidgets('tapping a lecture opens its details', (tester) async {
    when(
      () => cubit.state,
    ).thenReturn(loaded(TimetableMode.week, [tMobileLecture, tMovedLecture]));
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => BlocProvider<TimetableCubit>.value(
            value: cubit,
            child: TimetableView(layouts: layouts),
          ),
        ),
        GoRoute(
          path: AppRoutes.lectureDetails,
          builder: (_, state) =>
              Text('Details of ${state.pathParameters['lectureId']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        routerConfig: router,
      ),
    );

    await tester.tap(find.text('Linear Algebra'));
    await tester.pumpAndSettle();

    expect(find.text('Details of l2'), findsOneWidget);
  });

  testWidgets('TimetablePage gets its cubit for the student and loads', (
    tester,
  ) async {
    String? studentId;
    UserRole? role;
    getIt.registerSingleton(layouts);
    getIt.registerFactoryParam<TimetableCubit, String, UserRole>((
      id,
      userRole,
    ) {
      studentId = id;
      role = userRole;
      return cubit;
    });
    when(() => cubit.state).thenReturn(loaded(TimetableMode.day, []));

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TimetablePage(studentId: tStudentId),
      ),
    );

    expect(studentId, tStudentId);
    expect(role, UserRole.student);
    verify(() => cubit.load()).called(1);
    expect(find.byType(TimetableView), findsOneWidget);
  });

  testWidgets('students see moved and cancelled lecture notices', (
    tester,
  ) async {
    await pumpView(
      tester,
      loaded(TimetableMode.week, [tMovedLecture, tCancelledLecture]),
    );

    expect(find.text('This lecture was moved'), findsOneWidget);
    expect(find.text('This lecture is cancelled'), findsOneWidget);
    expect(find.text('The professor is at a conference.'), findsOneWidget);
    expect(find.textContaining('Room A1'), findsOneWidget);
    expect(find.text('Move / edit'), findsNothing);
    expect(find.text('Cancel lecture'), findsNothing);
  });

  testWidgets('professors can act on lectures that are not cancelled', (
    tester,
  ) async {
    await pumpView(
      tester,
      loaded(TimetableMode.week, [tLecture]),
      role: UserRole.professor,
    );

    expect(find.text('Move / edit'), findsOneWidget);
    expect(find.text('Cancel lecture'), findsOneWidget);
  });

  testWidgets('move dialog submits through the provided timetable cubit', (
    tester,
  ) async {
    await pumpView(
      tester,
      loaded(TimetableMode.day, [tLecture]),
      role: UserRole.professor,
    );
    when(
      () => cubit.move(
        lecture: tLecture,
        room: 'Room 4',
        startTime: tStart,
        endTime: tEnd,
      ),
    ).thenAnswer((_) async => true);

    await tester.tap(find.text('Move / edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Room 4');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    verify(
      () => cubit.move(
        lecture: tLecture,
        room: 'Room 4',
        startTime: tStart,
        endTime: tEnd,
      ),
    ).called(1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancel dialog submits its reason through the provided cubit', (
    tester,
  ) async {
    await pumpView(
      tester,
      loaded(TimetableMode.day, [tLecture]),
      role: UserRole.professor,
    );
    when(
      () => cubit.cancel(lecture: tLecture, reason: 'Room unavailable'),
    ).thenAnswer((_) async => true);

    await tester.tap(find.text('Cancel lecture'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Room unavailable');
    await tester.tap(find.text('Cancel lecture').last);
    await tester.pumpAndSettle();

    verify(
      () => cubit.cancel(lecture: tLecture, reason: 'Room unavailable'),
    ).called(1);
    expect(tester.takeException(), isNull);
  });

  group('views', () {
    testWidgets('with a single view, there is no view picker', (tester) async {
      await pumpView(tester, loaded(TimetableMode.day, [tMobileLecture]));

      expect(find.byTooltip('Change view'), findsNothing);
    });

    testWidgets('the list is the default view', (tester) async {
      await pumpView(
        tester,
        loaded(TimetableMode.week, [tMobileLecture]),
        views: bothLayouts,
      );

      expect(find.byTooltip('Change view'), findsOneWidget);
      expect(find.byType(LectureCard), findsOneWidget);
    });

    testWidgets('the app bar switches to the grid and back', (tester) async {
      await pumpView(
        tester,
        loaded(TimetableMode.week, [tMobileLecture, tCancelledLecture]),
        views: bothLayouts,
      );

      await tester.tap(find.byTooltip('Change view'));
      await tester.pumpAndSettle();
      expect(find.text('List'), findsOneWidget);
      await tester.tap(find.text('Grid'));
      await tester.pumpAndSettle();

      expect(find.byType(LectureCard), findsNothing);
      expect(find.byKey(const ValueKey('grid-entry-l1')), findsOneWidget);
      expect(find.text('Mon'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp(r'^Mobile Application Development, .*Cancelled$'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Change view'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('List'));
      await tester.pumpAndSettle();

      expect(find.byType(LectureCard), findsNWidgets(2));
    });

    testWidgets('the picker is translated in Croatian', (tester) async {
      await pumpView(
        tester,
        loaded(TimetableMode.day, [tMobileLecture]),
        views: bothLayouts,
        locale: const Locale('hr'),
      );

      await tester.tap(find.byTooltip('Promijeni prikaz'));
      await tester.pumpAndSettle();

      expect(find.text('Popis'), findsOneWidget);
      expect(find.text('Mreža'), findsOneWidget);
    });

    testWidgets('the grid also shows the error of a failed action', (
      tester,
    ) async {
      await pumpView(
        tester,
        TimetableLoaded(
          mode: TimetableMode.day,
          date: wednesday,
          today: wednesday,
          lectures: [tMobileLecture],
          actionFailure: const NetworkFailure(),
        ),
        views: TimetableLayouts(const [GridTimetableLayout()]),
      );

      expect(
        find.text('Please check your internet connection and try again.'),
        findsOneWidget,
      );
    });

    testWidgets('tapping a lecture of the grid opens its details', (
      tester,
    ) async {
      when(
        () => cubit.state,
      ).thenReturn(loaded(TimetableMode.day, [tMobileLecture]));
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => BlocProvider<TimetableCubit>.value(
              value: cubit,
              child: TimetableView(
                layouts: TimetableLayouts(const [GridTimetableLayout()]),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.lectureDetails,
            builder: (_, state) =>
                Text('Details of ${state.pathParameters['lectureId']}'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light,
          routerConfig: router,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('grid-entry-l1')));
      await tester.pumpAndSettle();

      expect(find.text('Details of l1'), findsOneWidget);
    });
  });
}
