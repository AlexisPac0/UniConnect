import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/timetable/domain/entities/taught_course.dart';
import 'package:uniconnect/features/timetable/domain/repositories/lecture_repository.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_taught_courses.dart';

import '../../fixtures.dart';

class MockLectureRepository extends Mock implements LectureRepository {}

void main() {
  late MockLectureRepository repository;
  late GetTaughtCourses useCase;

  setUp(() {
    repository = MockLectureRepository();
    useCase = GetTaughtCourses(repository);
  });

  test('returns the courses of the professor', () async {
    when(
      () => repository.getTaughtCourses('prof-1'),
    ).thenAnswer((_) async => const Success([tOtherCourse, tCourse]));

    final result = await useCase('prof-1');

    expect(result, const Success([tOtherCourse, tCourse]));
    verify(() => repository.getTaughtCourses('prof-1')).called(1);
  });

  test('forwards the failure of the repository', () async {
    when(
      () => repository.getTaughtCourses('prof-1'),
    ).thenAnswer((_) async => const Failure(NetworkFailure()));

    expect(
      await useCase('prof-1'),
      const Failure<List<TaughtCourse>>(NetworkFailure()),
    );
  });
}
