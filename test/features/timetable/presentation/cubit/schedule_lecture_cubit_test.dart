import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/session/app_session.dart';
import 'package:uniconnect/core/session/user_role.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_taught_courses.dart';
import 'package:uniconnect/features/timetable/domain/usecases/schedule_lecture.dart';
import 'package:uniconnect/features/timetable/presentation/cubit/schedule_lecture_cubit.dart';

import '../../fixtures.dart';

class MockGetTaughtCourses extends Mock implements GetTaughtCourses {}

class MockScheduleLecture extends Mock implements ScheduleLecture {}

void main() {
  final tParams = ScheduleLectureParams(
    course: tCourse,
    professorId: 'prof-1',
    professorName: 'Ana Horvat',
    title: 'Introduction to Flutter',
    room: 'Amphi Turing',
    startTime: tStart,
    endTime: tEnd,
  );

  late MockGetTaughtCourses getTaughtCourses;
  late MockScheduleLecture scheduleLecture;
  late AppSession session;

  setUpAll(() => registerFallbackValue(tParams));

  setUp(() {
    getTaughtCourses = MockGetTaughtCourses();
    scheduleLecture = MockScheduleLecture();
    session = AppSession(
      const SessionSignedIn(
        userId: 'prof-1',
        role: UserRole.professor,
        displayName: 'Ana Horvat',
      ),
    );
  });

  ScheduleLectureCubit buildCubit() {
    return ScheduleLectureCubit(
      getTaughtCourses: getTaughtCourses,
      scheduleLecture: scheduleLecture,
      session: session,
    );
  }

  Future<void> submit(ScheduleLectureCubit cubit) {
    return cubit.submit(
      course: tCourse,
      title: 'Introduction to Flutter',
      room: 'Amphi Turing',
      startTime: tStart,
      endTime: tEnd,
    );
  }

  test('starts by loading', () {
    expect(buildCubit().state, const ScheduleLectureLoading());
  });

  group('load', () {
    blocTest<ScheduleLectureCubit, ScheduleLectureState>(
      'shows the courses of the signed-in professor',
      setUp: () => when(
        () => getTaughtCourses('prof-1'),
      ).thenAnswer((_) async => const Success([tOtherCourse, tCourse])),
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => const [
        ScheduleLectureLoading(),
        ScheduleLectureReady(courses: [tOtherCourse, tCourse]),
      ],
    );

    blocTest<ScheduleLectureCubit, ScheduleLectureState>(
      'emits a load failure with the failure message',
      setUp: () => when(
        () => getTaughtCourses('prof-1'),
      ).thenAnswer((_) async => const Failure(NetworkFailure())),
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        const ScheduleLectureLoading(),
        ScheduleLectureLoadFailure(const NetworkFailure().message),
      ],
    );

    blocTest<ScheduleLectureCubit, ScheduleLectureState>(
      'fails without loading when nobody is signed in',
      setUp: () => session = AppSession(const SessionSignedOut()),
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => const [ScheduleLectureLoadFailure('Please sign in again.')],
      verify: (_) => verifyNever(() => getTaughtCourses(any())),
    );
  });

  group('submit', () {
    const ready = ScheduleLectureReady(courses: [tCourse]);

    blocTest<ScheduleLectureCubit, ScheduleLectureState>(
      'schedules the lecture as the signed-in professor',
      setUp: () => when(
        () => scheduleLecture(tParams),
      ).thenAnswer((_) async => Success(tLecture)),
      build: buildCubit,
      seed: () => ready,
      act: submit,
      expect: () => [
        const ScheduleLectureReady(courses: [tCourse], isSubmitting: true),
        ScheduleLectureSuccess(lecture: tLecture, courses: const [tCourse]),
      ],
      verify: (_) => verify(() => scheduleLecture(tParams)).called(1),
    );

    blocTest<ScheduleLectureCubit, ScheduleLectureState>(
      'shows the failure message on the form',
      setUp: () => when(
        () => scheduleLecture(tParams),
      ).thenAnswer((_) async => const Failure(NotCourseProfessorFailure())),
      build: buildCubit,
      seed: () => ready,
      act: submit,
      expect: () => [
        const ScheduleLectureReady(courses: [tCourse], isSubmitting: true),
        ScheduleLectureReady(
          courses: const [tCourse],
          errorMessage: const NotCourseProfessorFailure().message,
        ),
      ],
    );

    blocTest<ScheduleLectureCubit, ScheduleLectureState>(
      'clears the previous error when trying again',
      setUp: () => when(
        () => scheduleLecture(tParams),
      ).thenAnswer((_) async => Success(tLecture)),
      build: buildCubit,
      seed: () => ready.withError('Please enter a room.'),
      act: submit,
      expect: () => [
        const ScheduleLectureReady(courses: [tCourse], isSubmitting: true),
        ScheduleLectureSuccess(lecture: tLecture, courses: const [tCourse]),
      ],
    );

    for (final busy in <ScheduleLectureState>[
      const ScheduleLectureLoading(),
      const ScheduleLectureReady(courses: [tCourse], isSubmitting: true),
      ScheduleLectureSuccess(lecture: tLecture, courses: const [tCourse]),
    ]) {
      blocTest<ScheduleLectureCubit, ScheduleLectureState>(
        'does nothing in $busy',
        build: buildCubit,
        seed: () => busy,
        act: submit,
        expect: () => const <ScheduleLectureState>[],
        verify: (_) => verifyNever(() => scheduleLecture(any())),
      );
    }
  });

  blocTest<ScheduleLectureCubit, ScheduleLectureState>(
    'scheduleAnother shows the empty form again',
    build: buildCubit,
    seed: () =>
        ScheduleLectureSuccess(lecture: tLecture, courses: const [tCourse]),
    act: (cubit) => cubit.scheduleAnother(),
    expect: () => const [ScheduleLectureReady(courses: [tCourse])],
  );
}
