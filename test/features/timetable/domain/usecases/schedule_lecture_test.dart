import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:uniconnect/features/timetable/domain/repositories/lecture_repository.dart';
import 'package:uniconnect/features/timetable/domain/usecases/schedule_lecture.dart';

import '../../fixtures.dart';

class MockLectureRepository extends Mock implements LectureRepository {}

void main() {
  late MockLectureRepository repository;
  late ScheduleLecture useCase;

  setUpAll(() {
    registerFallbackValue(tCourse);
    registerFallbackValue(DateTime(2026));
  });

  setUp(() {
    repository = MockLectureRepository();
    useCase = ScheduleLecture(repository);
    when(
      () => repository.scheduleLecture(
        course: any(named: 'course'),
        professorId: any(named: 'professorId'),
        professorName: any(named: 'professorName'),
        room: any(named: 'room'),
        startTime: any(named: 'startTime'),
        endTime: any(named: 'endTime'),
        title: any(named: 'title'),
      ),
    ).thenAnswer((_) async => Success(tLecture));
  });

  ScheduleLectureParams params({
    String room = 'Amphi Turing',
    DateTime? start,
    DateTime? end,
    String? title = 'Introduction to Flutter',
  }) {
    return ScheduleLectureParams(
      course: tCourse,
      professorId: 'prof-1',
      professorName: 'Ana Horvat',
      room: room,
      startTime: start ?? tStart,
      endTime: end ?? tEnd,
      title: title,
    );
  }

  test('schedules the lecture with the trimmed room and title', () async {
    final result = await useCase(
      params(room: '  Amphi Turing ', title: ' Introduction to Flutter '),
    );

    expect(result, Success(tLecture));
    verify(
      () => repository.scheduleLecture(
        course: tCourse,
        professorId: 'prof-1',
        professorName: 'Ana Horvat',
        room: 'Amphi Turing',
        startTime: tStart,
        endTime: tEnd,
        title: 'Introduction to Flutter',
      ),
    ).called(1);
  });

  for (final title in [null, '', '   ']) {
    test('sends no title when it is "$title"', () async {
      await useCase(params(title: title));

      final captured = verify(
        () => repository.scheduleLecture(
          course: any(named: 'course'),
          professorId: any(named: 'professorId'),
          professorName: any(named: 'professorName'),
          room: any(named: 'room'),
          startTime: any(named: 'startTime'),
          endTime: any(named: 'endTime'),
          title: captureAny(named: 'title'),
        ),
      ).captured;
      expect(captured.single, isNull);
    });
  }

  Future<void> expectInvalid(ScheduleLectureParams invalid) async {
    final result = await useCase(invalid);

    expect(result, isA<Failure<Lecture>>());
    expect(
      (result as Failure<Lecture>).failure,
      isA<InvalidLectureFailure>(),
    );
    verifyNever(
      () => repository.scheduleLecture(
        course: any(named: 'course'),
        professorId: any(named: 'professorId'),
        professorName: any(named: 'professorName'),
        room: any(named: 'room'),
        startTime: any(named: 'startTime'),
        endTime: any(named: 'endTime'),
        title: any(named: 'title'),
      ),
    );
  }

  test('requires a room', () => expectInvalid(params(room: '   ')));

  test('rejects a lecture that ends before it starts', () {
    return expectInvalid(params(start: tEnd, end: tStart));
  });

  test('rejects a lecture that ends when it starts', () {
    return expectInvalid(params(start: tStart, end: tStart));
  });

  test('forwards the failure returned by the repository', () async {
    when(
      () => repository.scheduleLecture(
        course: any(named: 'course'),
        professorId: any(named: 'professorId'),
        professorName: any(named: 'professorName'),
        room: any(named: 'room'),
        startTime: any(named: 'startTime'),
        endTime: any(named: 'endTime'),
        title: any(named: 'title'),
      ),
    ).thenAnswer((_) async => const Failure(NotCourseProfessorFailure()));

    final result = await useCase(params());

    expect(result, const Failure<Lecture>(NotCourseProfessorFailure()));
  });

  test('network failures are forwarded too', () async {
    when(
      () => repository.scheduleLecture(
        course: any(named: 'course'),
        professorId: any(named: 'professorId'),
        professorName: any(named: 'professorName'),
        room: any(named: 'room'),
        startTime: any(named: 'startTime'),
        endTime: any(named: 'endTime'),
        title: any(named: 'title'),
      ),
    ).thenAnswer((_) async => const Failure(NetworkFailure()));

    expect(
      await useCase(params()),
      const Failure<Lecture>(NetworkFailure()),
    );
  });
}
