import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/presentation/cubit/lecture_details_cubit.dart';
import 'package:uniconnect/features/timetable/presentation/pages/lecture_details_page.dart';
import 'package:uniconnect/l10n/app_localizations.dart';

import '../../fixtures.dart';

class MockLectureDetailsCubit extends MockCubit<LectureDetailsState>
    implements LectureDetailsCubit {}

void main() {
  late MockLectureDetailsCubit cubit;

  setUp(() {
    cubit = MockLectureDetailsCubit();
    when(() => cubit.load(any())).thenAnswer((_) async {});
  });

  Future<void> pumpView(WidgetTester tester, LectureDetailsState state) async {
    when(() => cubit.state).thenReturn(state);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        home: BlocProvider<LectureDetailsCubit>.value(
          value: cubit,
          child: const LectureDetailsView(lectureId: 'l1'),
        ),
      ),
    );
  }

  testWidgets('shows a loader while loading', (tester) async {
    await pumpView(tester, const LectureDetailsLoading());

    expect(find.byType(AppLoader), findsOneWidget);
  });

  testWidgets('says when the lecture is not found, without retry', (
    tester,
  ) async {
    await pumpView(tester, const LectureDetailsNotFound());

    expect(find.text('Lecture not found'), findsOneWidget);
    expect(
      find.text(
        'This lecture could not be found. It may have been removed, or it is '
        'not part of your courses.',
      ),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('an error can be retried', (tester) async {
    await pumpView(tester, const LectureDetailsError(NetworkFailure()));

    expect(find.byType(ErrorState), findsOneWidget);
    await tester.tap(find.text('Retry'));

    verify(() => cubit.load('l1')).called(1);
  });

  testWidgets('shows the course, title, professor, room, date and time', (
    tester,
  ) async {
    await pumpView(tester, LectureDetailsLoaded(tMobileLecture));

    expect(find.text('CS302'), findsOneWidget);
    expect(find.text('Mobile Application Development'), findsOneWidget);
    expect(find.text('Navigation with go_router'), findsOneWidget);
    expect(find.text('Marko Martin'), findsOneWidget);
    expect(find.text('Lab B2'), findsOneWidget);
    expect(find.text('Wednesday, December 2, 2026'), findsOneWidget);
    expect(find.text('9:00 AM – 10:30 AM'), findsOneWidget);
    expect(find.text('Scheduled'), findsOneWidget);
    expect(find.text('This lecture is cancelled'), findsNothing);
    expect(find.text('This lecture was moved'), findsNothing);
  });

  testWidgets('a lecture without title shows no title', (tester) async {
    await pumpView(tester, LectureDetailsLoaded(tMovedLecture));

    expect(find.text('Linear Algebra'), findsOneWidget);
    expect(find.text('Navigation with go_router'), findsNothing);
  });

  group('cancelled', () {
    testWidgets('shows the status and the reason', (tester) async {
      await pumpView(tester, LectureDetailsLoaded(tCancelledLecture));

      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.text('This lecture is cancelled'), findsOneWidget);
      expect(find.text('The professor is at a conference.'), findsOneWidget);
    });

    testWidgets('says when no reason was given', (tester) async {
      await pumpView(
        tester,
        LectureDetailsLoaded(_withoutChangeDetails(tCancelledLecture)),
      );

      expect(find.text('No reason was given.'), findsOneWidget);
    });
  });

  group('moved', () {
    testWidgets('shows the new and the previous time and room', (tester) async {
      await pumpView(tester, LectureDetailsLoaded(tMovedLecture));

      expect(find.text('Moved'), findsOneWidget);
      expect(find.text('This lecture was moved'), findsOneWidget);
      expect(
        find.text('Previously: Tuesday, December 1, 2026'),
        findsOneWidget,
      );
      expect(find.text('1:00 PM – 2:30 PM · Room A1'), findsOneWidget);
      // The new ones, in the details card.
      expect(find.text('Wednesday, December 2, 2026'), findsOneWidget);
      expect(find.text('Amphi Turing'), findsOneWidget);
    });

    testWidgets('says when the previous time and room are unknown', (
      tester,
    ) async {
      await pumpView(
        tester,
        LectureDetailsLoaded(_withoutChangeDetails(tMovedLecture)),
      );

      expect(
        find.text('Its previous time and room are not known.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('LectureDetailsPage gets its cubit from get_it and loads', (
    tester,
  ) async {
    getIt.registerFactory<LectureDetailsCubit>(() => cubit);
    addTearDown(getIt.reset);
    when(() => cubit.state).thenReturn(LectureDetailsLoaded(tMobileLecture));

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LectureDetailsPage(lectureId: 'l1'),
      ),
    );

    verify(() => cubit.load('l1')).called(1);
    expect(find.byType(LectureDetailsView), findsOneWidget);
  });
}

/// [lecture] without its cancellation reason and previous details.
Lecture _withoutChangeDetails(Lecture lecture) {
  return Lecture(
    id: lecture.id,
    courseId: lecture.courseId,
    courseCode: lecture.courseCode,
    courseName: lecture.courseName,
    professorId: lecture.professorId,
    professorName: lecture.professorName,
    room: lecture.room,
    startTime: lecture.startTime,
    endTime: lecture.endTime,
    status: lecture.status,
    title: lecture.title,
  );
}
