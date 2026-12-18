import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/session/user_role.dart';
import 'package:uniconnect/features/timetable/domain/entities/date_range.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/entities/student_timetable.dart';
import 'package:uniconnect/features/timetable/domain/usecases/cancel_lecture.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_professor_lectures.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_student_timetable.dart';
import 'package:uniconnect/features/timetable/domain/usecases/move_lecture.dart';
import 'package:uniconnect/features/timetable/presentation/cubit/timetable_cubit.dart';

import '../../../../helpers/fake_connectivity_monitor.dart';
import '../../fixtures.dart';

class MockGetStudentTimetable extends Mock implements GetStudentTimetable {}

class MockGetProfessorLectures extends Mock implements GetProfessorLectures {}

class MockMoveLecture extends Mock implements MoveLecture {}

class MockCancelLecture extends Mock implements CancelLecture {}

void main() {
  late MockGetStudentTimetable getStudentTimetable;
  late MockGetProfessorLectures getProfessorLectures;
  late MockMoveLecture moveLecture;
  late MockCancelLecture cancelLecture;
  late FakeConnectivityMonitor connectivity;

  /// Midnight of Wednesday 2 December 2026, the day of [tNow].
  final wednesday = DateTime(2026, 12, 2);

  /// What the use case returns when the server answers.
  StudentTimetable online(List<Lecture> lectures) {
    return StudentTimetable(lectures: lectures, isOffline: false);
  }

  setUpAll(() {
    registerFallbackValue(
      StudentTimetableParams(studentId: tStudentId, range: tToday),
    );
    registerFallbackValue(
      MoveLectureParams(
        lecture: tMobileLecture,
        room: 'Room 4',
        startTime: tStart,
        endTime: tEnd,
      ),
    );
    registerFallbackValue(CancelLectureParams(lecture: tMobileLecture));
  });

  setUp(() {
    getStudentTimetable = MockGetStudentTimetable();
    getProfessorLectures = MockGetProfessorLectures();
    moveLecture = MockMoveLecture();
    cancelLecture = MockCancelLecture();
    connectivity = FakeConnectivityMonitor();
    when(
      () => getStudentTimetable(any()),
    ).thenAnswer((_) async => Success(online([])));
    when(
      () => getProfessorLectures(any()),
    ).thenAnswer((_) async => const Success(<Lecture>[]));
    when(
      () => moveLecture(any()),
    ).thenAnswer((_) async => Success(tMobileLecture));
    when(
      () => cancelLecture(any()),
    ).thenAnswer((_) async => Success(tCancelledLecture));
  });

  TimetableCubit buildCubit() => TimetableCubit(
    getStudentTimetable: getStudentTimetable,
    getProfessorLectures: getProfessorLectures,
    moveLecture: moveLecture,
    cancelLecture: cancelLecture,
    connectivity: connectivity,
    userId: tStudentId,
    role: UserRole.student,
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
      setUp: () => when(() => getStudentTimetable(any())).thenAnswer(
        (_) async => Success(online([tMobileLecture, tMovedLecture])),
      ),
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
      'emits the error, keeping the period, when loading fails',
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
          failure: const NetworkFailure(),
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
        failure: const NetworkFailure(),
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
    ).thenAnswer((_) async => Success(online([tMobileLecture]))),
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
      final slowToday = Completer<Result<StudentTimetable>>();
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
          slowToday.complete(Success(online([tMobileLecture])));
        });
        return Success(online([]));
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

  blocTest<TimetableCubit, TimetableState>(
    'loads and filters the selected range for a professor',
    setUp: () => when(() => getProfessorLectures('prof-1')).thenAnswer(
      (_) async =>
          Success([tMobileLecture, tMovedLecture, tLecture, tCancelledLecture]),
    ),
    build: () => TimetableCubit(
      getStudentTimetable: getStudentTimetable,
      getProfessorLectures: getProfessorLectures,
      moveLecture: moveLecture,
      cancelLecture: cancelLecture,
      connectivity: connectivity,
      userId: 'prof-1',
      role: UserRole.professor,
      now: () => tNow,
    ),
    act: (cubit) => cubit.setMode(TimetableMode.week),
    expect: () => [
      loading(TimetableMode.week, wednesday),
      TimetableLoaded(
        mode: TimetableMode.week,
        date: wednesday,
        today: wednesday,
        lectures: [tMobileLecture, tMovedLecture, tLecture, tCancelledLecture],
      ),
    ],
    verify: (_) {
      verify(() => getProfessorLectures('prof-1')).called(1);
      verifyNever(() => getStudentTimetable(any()));
    },
  );

  blocTest<TimetableCubit, TimetableState>(
    'moving a lecture refreshes the current period after success',
    build: () => TimetableCubit(
      getStudentTimetable: getStudentTimetable,
      getProfessorLectures: getProfessorLectures,
      moveLecture: moveLecture,
      cancelLecture: cancelLecture,
      connectivity: connectivity,
      userId: 'prof-1',
      role: UserRole.professor,
      now: () => tNow,
    ),
    seed: () => loaded(TimetableMode.day, wednesday),
    act: (cubit) async => expect(
      await cubit.move(
        lecture: tMobileLecture,
        room: 'Room 4',
        startTime: tStart,
        endTime: tEnd,
      ),
      isTrue,
    ),
    expect: () => [
      TimetableLoaded(
        mode: TimetableMode.day,
        date: wednesday,
        today: wednesday,
        lectures: const [],
        updatingLectureId: tMobileLecture.id,
      ),
      loaded(TimetableMode.day, wednesday),
    ],
    verify: (_) {
      verify(() => moveLecture(any())).called(1);
      verify(() => getProfessorLectures('prof-1')).called(1);
    },
  );

  group('offline', () {
    final yesterday = DateTime(2026, 12, 1, 18, 30);

    TimetableLoaded offline(List<Lecture> lectures) {
      return TimetableLoaded(
        mode: TimetableMode.day,
        date: wednesday,
        today: wednesday,
        lectures: lectures,
        isOffline: true,
        lastSyncedAt: yesterday,
      );
    }

    /// Simulates the network coming back, and waits for its effects.
    Future<void> reconnect() async {
      connectivity.reconnect();
      await Future<void>.delayed(Duration.zero);
    }

    blocTest<TimetableCubit, TimetableState>(
      'shows the cached lectures as offline, with their date',
      setUp: () => when(() => getStudentTimetable(any())).thenAnswer(
        (_) async => Success(
          StudentTimetable(
            lectures: [tMobileLecture],
            isOffline: true,
            lastSyncedAt: yesterday,
          ),
        ),
      ),
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        loading(TimetableMode.day, wednesday),
        offline([tMobileLecture]),
      ],
    );

    blocTest<TimetableCubit, TimetableState>(
      'refreshes without loader when the network comes back',
      setUp: () => when(() => getStudentTimetable(any())).thenAnswer(
        (_) async => Success(online([tMobileLecture, tMovedLecture])),
      ),
      build: buildCubit,
      seed: () => offline([tMobileLecture]),
      act: (_) => reconnect(),
      expect: () => [
        loaded(TimetableMode.day, wednesday, [tMobileLecture, tMovedLecture]),
      ],
      verify: (_) => expect(requestedRanges(), [tToday]),
    );

    blocTest<TimetableCubit, TimetableState>(
      'also refreshes a period that could not be loaded without network',
      build: buildCubit,
      seed: () => TimetableLoadError(
        mode: TimetableMode.day,
        date: wednesday,
        today: wednesday,
        failure: const NetworkFailure(),
      ),
      act: (_) => reconnect(),
      expect: () => [loaded(TimetableMode.day, wednesday)],
    );

    blocTest<TimetableCubit, TimetableState>(
      'does not refresh lectures that are already up to date',
      build: buildCubit,
      seed: () => loaded(TimetableMode.day, wednesday, [tMobileLecture]),
      act: (_) => reconnect(),
      expect: () => <TimetableState>[],
      verify: (_) => verifyNever(() => getStudentTimetable(any())),
    );

    blocTest<TimetableCubit, TimetableState>(
      'does not retry an error that is not due to the network',
      build: buildCubit,
      seed: () => TimetableLoadError(
        mode: TimetableMode.day,
        date: wednesday,
        today: wednesday,
        failure: const PermissionFailure(),
      ),
      act: (_) => reconnect(),
      expect: () => <TimetableState>[],
      verify: (_) => verifyNever(() => getStudentTimetable(any())),
    );

    test('stops listening to the network when closed', () async {
      final cubit = buildCubit();
      expect(connectivity.hasListener, isTrue);

      await cubit.close();

      expect(connectivity.hasListener, isFalse);
    });

    test('a professor timetable does not listen to the network', () {
      final cubit = TimetableCubit(
        getStudentTimetable: getStudentTimetable,
        getProfessorLectures: getProfessorLectures,
        moveLecture: moveLecture,
        cancelLecture: cancelLecture,
        connectivity: connectivity,
        userId: 'prof-1',
        role: UserRole.professor,
        now: () => tNow,
      );
      addTearDown(cubit.close);

      expect(connectivity.hasListener, isFalse);
    });
  });
}
