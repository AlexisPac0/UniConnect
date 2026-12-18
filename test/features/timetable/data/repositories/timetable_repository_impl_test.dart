import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/timetable/data/datasources/timetable_data_source.dart';
import 'package:uniconnect/features/timetable/data/datasources/timetable_sync_store.dart';
import 'package:uniconnect/features/timetable/data/models/lecture_model.dart';
import 'package:uniconnect/features/timetable/data/repositories/timetable_repository_impl.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/entities/student_timetable.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';

import '../../fixtures.dart';
import '../lecture_documents.dart';

class MockTimetableDataSource extends Mock implements TimetableDataSource {}

class MockTimetableSyncStore extends Mock implements TimetableSyncStore {}

void main() {
  late MockTimetableDataSource dataSource;
  late MockTimetableSyncStore syncStore;
  late TimetableRepositoryImpl repository;

  setUp(() {
    dataSource = MockTimetableDataSource();
    syncStore = MockTimetableSyncStore();
    when(
      () => syncStore.save(tStudentId, tThisWeek, tNow),
    ).thenAnswer((_) async {});
    repository = TimetableRepositoryImpl(
      dataSource,
      syncStore,
      now: () => tNow,
    );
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

      return (result as Failure<StudentTimetable>).failure;
    }

    /// Makes the data source return [lectures].
    void answerWith(List<Lecture> lectures, {required bool isFromCache}) {
      when(
        () => dataSource.getStudentLectures(tStudentId, tThisWeek),
      ).thenAnswer(
        (_) async => (
          lectures: [for (final lecture in lectures) lectureModel(lecture)],
          isFromCache: isFromCache,
        ),
      );
    }

    test('maps the models to entities, keeping their order', () async {
      answerWith([
        tMobileLecture,
        tMovedLecture,
        tCancelledLecture,
      ], isFromCache: false);

      final result = await repository.getStudentLectures(tStudentId, tThisWeek);

      expect(
        result,
        Success(
          StudentTimetable(
            lectures: [tMobileLecture, tMovedLecture, tCancelledLecture],
            isOffline: false,
            lastSyncedAt: tNow,
          ),
        ),
      );
    });

    test('no lecture is an empty list, not a failure', () async {
      answerWith([], isFromCache: false);

      expect(
        await repository.getStudentLectures(tStudentId, tThisWeek),
        Success(
          StudentTimetable(
            lectures: const [],
            isOffline: false,
            lastSyncedAt: tNow,
          ),
        ),
      );
    });

    test('saves the date of a read from the server', () async {
      answerWith([tMobileLecture], isFromCache: false);

      await repository.getStudentLectures(tStudentId, tThisWeek);

      verify(() => syncStore.save(tStudentId, tThisWeek, tNow)).called(1);
      verifyNoMoreInteractions(syncStore);
    });

    test('the cache is offline, with the date of the last sync', () async {
      final yesterday = DateTime(2026, 12, 1, 18, 30);
      when(
        () => syncStore.lastSync(tStudentId, tThisWeek),
      ).thenAnswer((_) async => yesterday);
      answerWith([tMobileLecture], isFromCache: true);

      expect(
        await repository.getStudentLectures(tStudentId, tThisWeek),
        Success(
          StudentTimetable(
            lectures: [tMobileLecture],
            isOffline: true,
            lastSyncedAt: yesterday,
          ),
        ),
      );
      verifyNever(() => syncStore.save(tStudentId, tThisWeek, tNow));
    });

    test('a synchronised period without lecture is empty offline', () async {
      when(
        () => syncStore.lastSync(tStudentId, tThisWeek),
      ).thenAnswer((_) async => tNow);
      answerWith([], isFromCache: true);

      expect(
        await repository.getStudentLectures(tStudentId, tThisWeek),
        Success(
          StudentTimetable(
            lectures: const [],
            isOffline: true,
            lastSyncedAt: tNow,
          ),
        ),
      );
    });

    test('a period not fully synchronised is a NetworkFailure', () async {
      when(
        () => syncStore.lastSync(tStudentId, tThisWeek),
      ).thenAnswer((_) async => null);
      answerWith([tMobileLecture], isFromCache: true);

      expect(
        await repository.getStudentLectures(tStudentId, tThisWeek),
        const Failure<StudentTimetable>(NetworkFailure()),
      );
    });

    test('dates that cannot be read are a NetworkFailure offline', () async {
      when(
        () => syncStore.lastSync(tStudentId, tThisWeek),
      ).thenThrow(StateError('storage'));
      answerWith([tMobileLecture], isFromCache: true);

      expect(
        await repository.getStudentLectures(tStudentId, tThisWeek),
        const Failure<StudentTimetable>(NetworkFailure()),
      );
    });

    test('a date that cannot be saved does not hide the lectures', () async {
      when(
        () => syncStore.save(tStudentId, tThisWeek, tNow),
      ).thenThrow(StateError('storage'));
      answerWith([tMobileLecture], isFromCache: false);

      final result = await repository.getStudentLectures(tStudentId, tThisWeek);

      expect(result.isSuccess, isTrue);
    });

    test('a failed read does not save a date', () async {
      await failureFor(firebaseError('unavailable'));

      verifyZeroInteractions(syncStore);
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
        completion(isA<Failure<StudentTimetable>>()),
        reason: '$error',
      );
      await expectLater(
        repository.getLecture('l1'),
        completion(isA<Failure<Lecture>>()),
        reason: '$error',
      );
    }
  });

  group('offline, with the real sync store', () {
    late bool isOnline;
    late DateTime now;

    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      isOnline = true;
      now = tNow;
      registerFallbackValue(tToday);
      when(() => dataSource.getStudentLectures(tStudentId, any())).thenAnswer(
        (_) async => (lectures: <LectureModel>[], isFromCache: !isOnline),
      );
      repository = TimetableRepositoryImpl(
        dataSource,
        SharedPreferencesTimetableSyncStore(SharedPreferencesAsync()),
        now: () => now,
      );
    });

    test('a synchronised day without lecture stays visible', () async {
      await repository.getStudentLectures(tStudentId, tToday);
      isOnline = false;

      expect(
        await repository.getStudentLectures(tStudentId, tToday),
        Success(
          StudentTimetable(
            lectures: const [],
            isOffline: true,
            lastSyncedAt: tNow,
          ),
        ),
      );
    });

    test('a week with a single synchronised day is a failure', () async {
      await repository.getStudentLectures(tStudentId, tToday);
      isOnline = false;

      expect(
        await repository.getStudentLectures(tStudentId, tThisWeek),
        const Failure<StudentTimetable>(NetworkFailure()),
      );
    });

    test('a week has the date of its oldest synchronised day', () async {
      await repository.getStudentLectures(tStudentId, tThisWeek);
      now = tNow.add(const Duration(hours: 3));
      await repository.getStudentLectures(tStudentId, tToday);
      isOnline = false;

      final result = await repository.getStudentLectures(tStudentId, tThisWeek);

      expect((result as Success<StudentTimetable>).value.lastSyncedAt, tNow);
    });
  });
}
