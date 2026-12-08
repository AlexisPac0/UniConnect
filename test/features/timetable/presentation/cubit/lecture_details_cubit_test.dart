import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_lecture_details.dart';
import 'package:uniconnect/features/timetable/presentation/cubit/lecture_details_cubit.dart';

import '../../fixtures.dart';

class MockGetLectureDetails extends Mock implements GetLectureDetails {}

void main() {
  late MockGetLectureDetails getLectureDetails;

  setUp(() => getLectureDetails = MockGetLectureDetails());

  LectureDetailsCubit buildCubit() => LectureDetailsCubit(getLectureDetails);

  test('starts loading', () {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    expect(cubit.state, const LectureDetailsLoading());
  });

  blocTest<LectureDetailsCubit, LectureDetailsState>(
    'emits the lecture',
    setUp: () => when(
      () => getLectureDetails('l2'),
    ).thenAnswer((_) async => Success(tMovedLecture)),
    build: buildCubit,
    act: (cubit) => cubit.load('l2'),
    expect: () => [
      const LectureDetailsLoading(),
      LectureDetailsLoaded(tMovedLecture),
    ],
  );

  blocTest<LectureDetailsCubit, LectureDetailsState>(
    'emits not found when the lecture does not exist',
    setUp: () => when(
      () => getLectureDetails('l9'),
    ).thenAnswer((_) async => const Failure(LectureNotFoundFailure())),
    build: buildCubit,
    act: (cubit) => cubit.load('l9'),
    expect: () => [
      const LectureDetailsLoading(),
      LectureDetailsNotFound(const LectureNotFoundFailure().message),
    ],
  );

  blocTest<LectureDetailsCubit, LectureDetailsState>(
    'emits the error message of other failures',
    setUp: () => when(
      () => getLectureDetails('l1'),
    ).thenAnswer((_) async => const Failure(NetworkFailure())),
    build: buildCubit,
    act: (cubit) => cubit.load('l1'),
    expect: () => [
      const LectureDetailsLoading(),
      LectureDetailsError(const NetworkFailure().message),
    ],
  );
}
