import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/timetable/data/datasources/timetable_data_source.dart';
import 'package:uniconnect/features/timetable/data/repositories/timetable_repository_impl.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';

import '../../fixtures.dart';
import '../lecture_documents.dart';

class MockTimetableDataSource extends Mock implements TimetableDataSource {}

void main() {
  late MockTimetableDataSource dataSource;
  late TimetableRepositoryImpl repository;

  setUp(() {
    dataSource = MockTimetableDataSource();
    repository = TimetableRepositoryImpl(dataSource);
  });

  FirebaseException firebaseError(String code) =>
      FirebaseException(plugin: 'cloud_firestore', code: code);

  group('getStudentLectures', () {
    /// Makes the data source throw [error] and returns the resulting failure.
    Future<AppFailure> failureFor(Object error) async {
      when(
        () => dataSource.getStudentLectures(tStudentId, tThisWeek),
      ).thenThrow(error);

      final result = await repository.getStudentLectures(tStudentId, tThisWeek);

      return (result as Failure<List<Lecture>>).failure;
    }

    test('maps the models to entities, keeping their order', () async {
      when(
        () => dataSource.getStudentLectures(tStudentId, tThisWeek),
      ).thenAnswer(
        (_) async => [
          lectureModel(tMobileLecture),
          lectureModel(tMovedLecture),
          lectureModel(tCancelledLecture),
        ],
      );

      final result = await repository.getStudentLectures(tStudentId, tThisWeek);

      expect(
        result,
        Success([tMobileLecture, tMovedLecture, tCancelledLecture]),
      );
    });

    test('no lecture is an empty list, not a failure', () async {
      when(
        () => dataSource.getStudentLectures(tStudentId, tToday),
      ).thenAnswer((_) async => []);

      expect(
        await repository.getStudentLectures(tStudentId, tToday),
        const Success(<Lecture>[]),
      );
    });

    test('Firestore errors are mapped', () async {
      expect(
        await failureFor(firebaseError('unavailable')),
        const NetworkFailure(),
      );
      expect(
        await failureFor(firebaseError('permission-denied')),
        const PermissionFailure(),
      );
    });

    <String, Object>{
      'another Firestore error': firebaseError('failed-precondition'),
      'an invalid document': const FormatException('bad status'),
      'an error': StateError('boom'),
    }.forEach((label, error) {
      test('$label returns an UnexpectedFailure keeping the cause', () async {
        final failure = await failureFor(error);

        expect(failure, isA<UnexpectedFailure>());
        expect(
          failure.message,
          'Could not load your timetable. Please try again.',
        );
        expect((failure as UnexpectedFailure).cause, same(error));
      });
    });
  });

  group('getLecture', () {
    Future<AppFailure> failureFor(Object error) async {
      when(() => dataSource.getLecture('l1')).thenThrow(error);

      final result = await repository.getLecture('l1');

      return (result as Failure<Lecture>).failure;
    }

    test('maps the model to the entity', () async {
      when(
        () => dataSource.getLecture('l2'),
      ).thenAnswer((_) async => lectureModel(tMovedLecture));

      expect(await repository.getLecture('l2'), Success(tMovedLecture));
    });

    test('a missing lecture returns a LectureNotFoundFailure', () async {
      when(() => dataSource.getLecture('l1')).thenAnswer((_) async => null);

      expect(
        await repository.getLecture('l1'),
        const Failure<Lecture>(LectureNotFoundFailure()),
      );
    });

    test(
      'a denied or missing lecture returns a LectureNotFoundFailure',
      () async {
        expect(
          await failureFor(firebaseError('permission-denied')),
          const LectureNotFoundFailure(),
        );
        expect(
          await failureFor(firebaseError('not-found')),
          const LectureNotFoundFailure(),
        );
      },
    );

    test('Firestore "unavailable" returns a NetworkFailure', () async {
      expect(
        await failureFor(firebaseError('unavailable')),
        const NetworkFailure(),
      );
    });

    test('anything else returns an UnexpectedFailure', () async {
      final error = StateError('boom');

      final failure = await failureFor(error);

      expect(failure, isA<UnexpectedFailure>());
      expect(failure.message, 'Could not load this lecture. Please try again.');
      expect((failure as UnexpectedFailure).cause, same(error));
    });
  });

  test('never throws, whatever the data source throws', () async {
    for (final error in <Object>[
      firebaseError('unavailable'),
      firebaseError('permission-denied'),
      firebaseError('internal'),
      const FormatException('invalid'),
      Exception('boom'),
      'not even an exception',
    ]) {
      when(
        () => dataSource.getStudentLectures(tStudentId, tToday),
      ).thenThrow(error);
      when(() => dataSource.getLecture('l1')).thenThrow(error);

      await expectLater(
        repository.getStudentLectures(tStudentId, tToday),
        completion(isA<Failure<List<Lecture>>>()),
        reason: '$error',
      );
      await expectLater(
        repository.getLecture('l1'),
        completion(isA<Failure<Lecture>>()),
        reason: '$error',
      );
    }
  });
}
