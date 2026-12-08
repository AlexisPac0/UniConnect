import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/timetable/domain/entities/date_range.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_student_timetable.dart';
import 'package:uniconnect/features/timetable/presentation/cubit/timetable_cubit.dart';

import '../../fixtures.dart';

class MockGetStudentTimetable extends Mock implements GetStudentTimetable {}

void main() {
  late MockGetStudentTimetable getStudentTimetable;

  /// Midnight of Wednesday 2 December 2026, the day of [tNow].
  final wednesday = DateTime(2026, 12, 2);

  setUpAll(() {
    registerFallbackValue(
      StudentTimetableParams(studentId: tStudentId, range: tToday),
    );
  });

  setUp(() {
    getStudentTimetable = MockGetStudentTimetable();
    when(
      () => getStudentTimetable(any()),
    ).thenAnswer((_) async => const Success(<Lecture>[]));
  });

  TimetableCubit buildCubit() => TimetableCubit(
    getStudentTimetable: getStudentTimetable,
    studentId: tStudentId,
    now: () => tNow,
  );

  /// The ranges requested from the use case, in order.
  List<DateRange> requestedRanges() {
    return [
      for (final params in verify(
        () => getStudentTimetable(captureAny()),
      ).captured)
        (params as StudentTimetableParams).range,
    ];
  }

  TimetableLoading loading(TimetableMode mode, DateTime date) {
    return TimetableLoading(mode: mode, date: date, today: wednesday);
  }

  TimetableLoaded loaded(
    TimetableMode mode,
    DateTime date, [
    List<Lecture> lectures = const [],
  ]) {
    return TimetableLoaded(
      mode: mode,
      date: date,
      today: wednesday,
      lectures: lectures,
    );
  }

  test('starts on the day view of today, loading', () {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    expect(cubit.state, loading(TimetableMode.day, wednesday));
    expect(cubit.state.range, tToday);
  });

  group('load', () {
    blocTest<TimetableCubit, TimetableState>(
      'emits the lectures of today for the signed-in student',
      setUp: () => when(
        () => getStudentTimetable(any()),
      ).thenAnswer((_) async => Success([tMobileLecture, tMovedLecture])),
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        loading(TimetableMode.day, wednesday),
        loaded(TimetableMode.day, wednesday, [tMobileLecture, tMovedLecture]),
      ],
      verify: (_) {
        verify(
          () => getStudentTimetable(
            StudentTimetableParams(studentId: tStudentId, range: tToday),
          ),
        ).called(1);
      },
    );

    blocTest<TimetableCubit, TimetableState>(
      'emits an empty list when there is no lecture',
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        loading(TimetableMode.day, wednesday),
        loaded(TimetableMode.day, wednesday),
      ],
    );

    blocTest<TimetableCubit, TimetableState>(
      'emits the error message, keeping the period, when loading fails',
      setUp: () => when(
        () => getStudentTimetable(any()),
      ).thenAnswer((_) async => const Failure(NetworkFailure())),
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        loading(TimetableMode.day, wednesday),
        TimetableLoadError(
          mode: TimetableMode.day,
          date: wednesday,
          today: wednesday,
          message: const NetworkFailure().message,
        ),
      ],
    );

    blocTest<TimetableCubit, TimetableState>(
      'retrying after an error reloads the same period',
      build: buildCubit,
      seed: () => TimetableLoadError(
        mode: TimetableMode.week,
        date: DateTime(2026, 12, 9),
        today: wednesday,
        message: 'Offline',
      ),
      act: (cubit) => cubit.load(),
      expect: () => [
        loading(TimetableMode.week, DateTime(2026, 12, 9)),
        loaded(TimetableMode.week, DateTime(2026, 12, 9)),
      ],
    );
  });

  blocTest<TimetableCubit, TimetableState>(
    'refresh reloads without showing the loader',
    setUp: () => when(
      () => getStudentTimetable(any()),
    ).thenAnswer((_) async => Success([tMobileLecture])),
    build: buildCubit,
    seed: () => loaded(TimetableMode.day, wednesday),
    act: (cubit) => cubit.refresh(),
    expect: () => [
      loaded(TimetableMode.day, wednesday, [tMobileLecture]),
    ],
  );

  group('setMode', () {
    blocTest<TimetableCubit, TimetableState>(
      'week loads the week of the selected day',
      build: buildCubit,
      seed: () => loaded(TimetableMode.day, wednesday),
      act: (cubit) => cubit.setMode(TimetableMode.week),
      expect: () => [
        loading(TimetableMode.week, wednesday),
        loaded(TimetableMode.week, wednesday),
      ],
      verify: (_) => expect(requestedRanges(), [tThisWeek]),
    );

    blocTest<TimetableCubit, TimetableState>(
      'day goes back to the selected day',
      build: buildCubit,
      seed: () => loaded(TimetableMode.week, DateTime(2026, 12, 9)),
      act: (cubit) => cubit.setMode(TimetableMode.day),
      expect: () => [
        loading(TimetableMode.day, DateTime(2026, 12, 9)),
        loaded(TimetableMode.day, DateTime(2026, 12, 9)),
      ],
    );

    blocTest<TimetableCubit, TimetableState>(
      'selecting the current mode does nothing',
      build: buildCubit,
      seed: () => loaded(TimetableMode.day, wednesday),
      act: (cubit) => cubit.setMode(TimetableMode.day),
      expect: () => <TimetableState>[],
      verify: (_) => verifyNever(() => getStudentTimetable(any())),
    );
  });

  group('navigation', () {
    blocTest<TimetableCubit, TimetableState>(
      'next and previous move by one day in the day view',
      build: buildCubit,
      seed: () => loaded(TimetableMode.day, wednesday),
      act: (cubit) async {
        await cubit.next();
        await cubit.previous();
        await cubit.previous();
      },
      verify: (cubit) {
        expect(cubit.state, loaded(TimetableMode.day, DateTime(2026, 12, 1)));
        expect(requestedRanges(), [
          DateRange.day(DateTime(2026, 12, 3)),
          tToday,
          DateRange.day(DateTime(2026, 12, 1)),
        ]);
      },
    );

    blocTest<TimetableCubit, TimetableState>(
      'next and previous move by one week in the week view',
      build: buildCubit,
      seed: () => loaded(TimetableMode.week, wednesday),
      act: (cubit) async {
        await cubit.next();
        await cubit.previous();
        await cubit.previous();
      },
      verify: (cubit) {
        expect(cubit.state, loaded(TimetableMode.week, DateTime(2026, 11, 25)));
        expect(requestedRanges(), [
          DateRange(DateTime(2026, 12, 7), DateTime(2026, 12, 14)),
          tThisWeek,
          DateRange(DateTime(2026, 11, 23), DateTime(2026, 11, 30)),
        ]);
      },
    );

    blocTest<TimetableCubit, TimetableState>(
      'goToToday comes back to today, keeping the mode',
      build: buildCubit,
      seed: () => loaded(TimetableMode.week, DateTime(2027, 1, 20)),
      act: (cubit) => cubit.goToToday(),
      expect: () => [
        loading(TimetableMode.week, wednesday),
        loaded(TimetableMode.week, wednesday),
      ],
    );
  });

  blocTest<TimetableCubit, TimetableState>(
    'only the result of the last request is shown',
    setUp: () {
      final slowToday = Completer<Result<List<Lecture>>>();
      when(
        () => getStudentTimetable(
          StudentTimetableParams(studentId: tStudentId, range: tToday),
        ),
      ).thenAnswer((_) => slowToday.future);
      when(
        () => getStudentTimetable(
          StudentTimetableParams(
            studentId: tStudentId,
            range: DateRange.day(DateTime(2026, 12, 3)),
          ),
        ),
      ).thenAnswer((_) async {
        // Today's answer arrives after tomorrow's.
        Future<void>.delayed(Duration.zero, () {
          slowToday.complete(Success([tMobileLecture]));
        });
        return const Success([]);
      });
    },
    build: buildCubit,
    act: (cubit) async {
      unawaited(cubit.load());
      await cubit.next();
      await Future<void>.delayed(const Duration(milliseconds: 10));
    },
    expect: () => [
      loading(TimetableMode.day, wednesday),
      loading(TimetableMode.day, DateTime(2026, 12, 3)),
      loaded(TimetableMode.day, DateTime(2026, 12, 3)),
    ],
  );

  test('days groups the lectures by day, in order', () {
    final state = loaded(TimetableMode.week, wednesday, [
      tMobileLecture,
      tMovedLecture,
      tCancelledLecture,
    ]);

    final days = state.days;
    expect(
      [for (final (:day, lectures: _) in days) day],
      [DateTime(2026, 12, 2), DateTime(2026, 12, 4)],
    );
    expect(days.first.lectures, [tMobileLecture, tMovedLecture]);
    expect(days.last.lectures, [tCancelledLecture]);
    expect(loaded(TimetableMode.week, wednesday).days, isEmpty);
  });
}
