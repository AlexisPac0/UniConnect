import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/repositories/timetable_repository.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_student_timetable.dart';

import '../../fixtures.dart';

class MockTimetableRepository extends Mock implements TimetableRepository {}

void main() {
  late MockTimetableRepository repository;
  late GetStudentTimetable getStudentTimetable;

  setUp(() {
    repository = MockTimetableRepository();
    getStudentTimetable = GetStudentTimetable(repository);
  });

  test('returns the lectures of the student in the range', () async {
    when(
      () => repository.getStudentLectures(tStudentId, tThisWeek),
    ).thenAnswer((_) async => Success([tMobileLecture, tMovedLecture]));

    final result = await getStudentTimetable(
      StudentTimetableParams(studentId: tStudentId, range: tThisWeek),
    );

    expect(result, Success([tMobileLecture, tMovedLecture]));
  });

  test('passes the failures of the repository through', () async {
    when(
      () => repository.getStudentLectures(tStudentId, tToday),
    ).thenAnswer((_) async => const Failure(NetworkFailure()));

    final result = await getStudentTimetable(
      StudentTimetableParams(studentId: tStudentId, range: tToday),
    );

    expect(result, const Failure<List<Lecture>>(NetworkFailure()));
  });

  test('a blank student id fails without calling the repository', () async {
    final result = await getStudentTimetable(
      StudentTimetableParams(studentId: '  ', range: tToday),
    );

    expect(result, const Failure<List<Lecture>>(PermissionFailure()));
    verifyZeroInteractions(repository);
  });
}
