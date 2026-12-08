import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/repositories/lecture_repository.dart';
import 'package:uniconnect/features/timetable/domain/usecases/cancel_lecture.dart';
import 'package:uniconnect/features/timetable/domain/usecases/move_lecture.dart';

import '../../fixtures.dart';

class MockLectureRepository extends Mock implements LectureRepository {}

void main() {
  late MockLectureRepository repository;
  late MoveLecture move;
  late CancelLecture cancel;

  setUpAll(() {
    registerFallbackValue(tLecture);
    registerFallbackValue(DateTime(2026));
  });

  setUp(() {
    repository = MockLectureRepository();
    move = MoveLecture(repository);
    cancel = CancelLecture(repository);
  });

  test('validates and trims a move before saving', () async {
    when(
      () => repository.moveLecture(
        lecture: any(named: 'lecture'),
        room: any(named: 'room'),
        startTime: any(named: 'startTime'),
        endTime: any(named: 'endTime'),
      ),
    ).thenAnswer((_) async => Success(tLecture));

    await move(
      MoveLectureParams(
        lecture: tLecture,
        room: ' Room 4 ',
        startTime: tStart.add(const Duration(days: 1)),
        endTime: tEnd.add(const Duration(days: 1)),
      ),
    );
    verify(
      () => repository.moveLecture(
        lecture: tLecture,
        room: 'Room 4',
        startTime: tStart.add(const Duration(days: 1)),
        endTime: tEnd.add(const Duration(days: 1)),
      ),
    ).called(1);

    for (final params in [
      MoveLectureParams(
        lecture: tLecture,
        room: ' ',
        startTime: tStart,
        endTime: tEnd,
      ),
      MoveLectureParams(
        lecture: tLecture,
        room: tLecture.room,
        startTime: tLecture.startTime,
        endTime: tLecture.endTime,
      ),
      MoveLectureParams(
        lecture: tLecture,
        room: 'Room 4',
        startTime: tEnd,
        endTime: tStart,
      ),
    ]) {
      expect(await move(params), isA<Failure<Lecture>>());
    }
    verifyNever(
      () => repository.moveLecture(
        lecture: any(named: 'lecture'),
        room: any(named: 'room'),
        startTime: any(named: 'startTime'),
        endTime: any(named: 'endTime'),
      ),
    );
  });

  test('trims a cancellation reason and omits a blank one', () async {
    when(
      () => repository.cancelLecture(
        lecture: any(named: 'lecture'),
        reason: any(named: 'reason'),
      ),
    ).thenAnswer((_) async => Success(tLecture));

    for (final reason in [' Room unavailable ', '  ']) {
      await cancel(CancelLectureParams(lecture: tLecture, reason: reason));
    }

    final reasons = verify(
      () => repository.cancelLecture(
        lecture: tLecture,
        reason: captureAny(named: 'reason'),
      ),
    ).captured;
    expect(reasons, ['Room unavailable', null]);
  });
}
