import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:uniconnect/features/timetable/presentation/cubit/schedule_lecture_cubit.dart';
import 'package:uniconnect/features/timetable/presentation/pages/schedule_lecture_page.dart';
import 'package:uniconnect/l10n/app_localizations.dart';

import '../../fixtures.dart';

class MockScheduleLectureCubit extends MockCubit<ScheduleLectureState>
    implements ScheduleLectureCubit {}

void main() {
  final tDay = DateTime(2026, 12, 3);

  late MockScheduleLectureCubit cubit;

  setUpAll(() {
    registerFallbackValue(tCourse);
    registerFallbackValue(DateTime(2026));
  });

  setUp(() {
    cubit = MockScheduleLectureCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
    when(
      () => cubit.submit(
        course: any(named: 'course'),
        room: any(named: 'room'),
        startTime: any(named: 'startTime'),
        endTime: any(named: 'endTime'),
        title: any(named: 'title'),
      ),
    ).thenAnswer((_) async {});
  });

  tearDown(() => getIt.reset());

  Future<void> pumpView(WidgetTester tester, ScheduleLectureState state) async {
    when(() => cubit.state).thenReturn(state);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<ScheduleLectureCubit>.value(
          value: cubit,
          child: ScheduleLectureView(initialDate: tDay),
        ),
      ),
    );
  }

  Finder roomField() => find.widgetWithText(TextFormField, 'Room');
  Finder titleField() => find.widgetWithText(TextFormField, 'Title (optional)');
  Finder submitButton() => find.widgetWithText(AppButton, 'Schedule lecture');

  testWidgets('shows a loader while loading the courses', (tester) async {
    await pumpView(tester, const ScheduleLectureLoading());

    expect(find.byType(AppLoader), findsOneWidget);
  });

  testWidgets('shows the load error with a retry button', (tester) async {
    await pumpView(
      tester,
      const ScheduleLectureLoadFailure(UnexpectedFailure()),
    );

    expect(
      find.text('Could not load your courses. Please try again.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Retry'));

    verify(() => cubit.load()).called(1);
  });

  testWidgets('explains when the professor teaches no course', (tester) async {
    await pumpView(tester, const ScheduleLectureReady(courses: []));

    expect(find.text('No course to schedule'), findsOneWidget);
    expect(submitButton(), findsNothing);
  });

  testWidgets('schedules the lecture with the values of the form', (
    tester,
  ) async {
    await pumpView(tester, const ScheduleLectureReady(courses: [tCourse]));

    await tester.enterText(titleField(), 'Introduction to Flutter');
    await tester.enterText(roomField(), 'Amphi Turing');
    await tester.ensureVisible(submitButton());
    await tester.tap(submitButton());
    await tester.pump();

    verify(
      () => cubit.submit(
        course: tCourse,
        title: 'Introduction to Flutter',
        room: 'Amphi Turing',
        startTime: DateTime(2026, 12, 3, 8),
        endTime: DateTime(2026, 12, 3, 9, 30),
      ),
    ).called(1);
  });

  testWidgets('requires a room before submitting', (tester) async {
    await pumpView(tester, const ScheduleLectureReady(courses: [tCourse]));

    await tester.ensureVisible(submitButton());
    await tester.tap(submitButton());
    await tester.pump();

    expect(find.text('Please enter a room.'), findsOneWidget);
    verifyNever(
      () => cubit.submit(
        course: any(named: 'course'),
        room: any(named: 'room'),
        startTime: any(named: 'startTime'),
        endTime: any(named: 'endTime'),
        title: any(named: 'title'),
      ),
    );
  });

  testWidgets('requires a course when the professor teaches several', (
    tester,
  ) async {
    await pumpView(
      tester,
      const ScheduleLectureReady(courses: [tOtherCourse, tCourse]),
    );

    await tester.enterText(roomField(), 'Amphi Turing');
    await tester.ensureVisible(submitButton());
    await tester.tap(submitButton());
    await tester.pump();

    expect(find.text('Please choose a course.'), findsOneWidget);
  });

  testWidgets('shows the error of the last attempt', (tester) async {
    await pumpView(
      tester,
      const ScheduleLectureReady(
        courses: [tCourse],
        failure: LectureEndsBeforeStartFailure(),
      ),
    );

    expect(find.text('The lecture must end after it starts.'), findsOneWidget);
  });

  testWidgets('disables the form while submitting', (tester) async {
    await pumpView(
      tester,
      const ScheduleLectureReady(courses: [tCourse], isSubmitting: true),
    );

    expect(tester.widget<TextFormField>(roomField()).enabled, isFalse);
    expect(tester.widget<AppButton>(submitButton()).isLoading, isTrue);
  });

  testWidgets('confirms the scheduled lecture', (tester) async {
    await pumpView(
      tester,
      ScheduleLectureSuccess(lecture: tLecture, courses: const [tCourse]),
    );

    expect(find.text('Lecture scheduled'), findsOneWidget);
    expect(find.text('CS302 - Mobile Application Development'), findsOneWidget);
    expect(find.text('Amphi Turing'), findsOneWidget);

    await tester.ensureVisible(find.text('Schedule another lecture'));
    await tester.tap(find.text('Schedule another lecture'));

    verify(() => cubit.scheduleAnother()).called(1);
  });

  testWidgets('ScheduleLecturePage gets its cubit from get_it and loads', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(const ScheduleLectureLoading());
    getIt.registerFactory<ScheduleLectureCubit>(() => cubit);

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ScheduleLecturePage(),
      ),
    );

    expect(find.byType(ScheduleLectureView), findsOneWidget);
    verify(() => cubit.load()).called(1);
  });
}
