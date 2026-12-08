import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:uniconnect/features/timetable/domain/repositories/timetable_repository.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_lecture_details.dart';

import '../../fixtures.dart';

class MockTimetableRepository extends Mock implements TimetableRepository {}

void main() {
  late MockTimetableRepository repository;
  late GetLectureDetails getLectureDetails;

  setUp(() {
    repository = MockTimetableRepository();
    getLectureDetails = GetLectureDetails(repository);
  });

  test('returns the lecture of the repository', () async {
    when(
      () => repository.getLecture('l1'),
    ).thenAnswer((_) async => Success(tMobileLecture));

    expect(await getLectureDetails('l1'), Success(tMobileLecture));
  });

  test('passes the failures of the repository through', () async {
    when(
      () => repository.getLecture('l1'),
    ).thenAnswer((_) async => const Failure(LectureNotFoundFailure()));

    expect(
      await getLectureDetails('l1'),
      const Failure<Lecture>(LectureNotFoundFailure()),
    );
  });

  test('a blank id fails without calling the repository', () async {
    expect(
      await getLectureDetails(' '),
      const Failure<Lecture>(LectureNotFoundFailure()),
    );
    verifyZeroInteractions(repository);
  });
}
