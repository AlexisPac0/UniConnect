import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/timetable/data/datasources/lecture_data_source.dart';
import 'package:uniconnect/features/timetable/data/models/lecture_model.dart';
import 'package:uniconnect/features/timetable/data/models/taught_course_model.dart';
import 'package:uniconnect/features/timetable/data/repositories/lecture_repository_impl.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/entities/taught_course.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';

import '../../fixtures.dart';

class MockLectureDataSource extends Mock implements LectureDataSource {}

FirebaseException firebaseError(String code) {
  return FirebaseException(plugin: 'cloud_firestore', code: code);
}

void main() {
  late MockLectureDataSource dataSource;
  late LectureRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      LectureModel(
        id: '',
        courseId: '',
        courseCode: '',
        courseName: '',
        professorId: '',
        professorName: '',
        room: '',
        startTime: DateTime(2026),
        endTime: DateTime(2026),
        status: LectureStatus.scheduled,
      ),
    );
  });

  setUp(() {
    dataSource = MockLectureDataSource();
    repository = LectureRepositoryImpl(dataSource);
  });

  group('getTaughtCourses', () {
    test('returns the courses of the data source', () async {
      when(() => dataSource.getTaughtCourses('prof-1')).thenAnswer(
        (_) async => const [
          TaughtCourseModel(
            id: 'course-2',
            code: 'CS101',
            name: 'Programming 1',
          ),
          TaughtCourseModel(
            id: 'course-1',
            code: 'CS302',
            name: 'Mobile Application Development',
          ),
        ],
      );

      final result = await repository.getTaughtCourses('prof-1');

      expect(result, const Success([tOtherCourse, tCourse]));
    });

    Future<AppFailure> loadFailure(Object error) async {
      when(() => dataSource.getTaughtCourses('prof-1')).thenThrow(error);
      final result = await repository.getTaughtCourses('prof-1');
      expect(result, isA<Failure<List<TaughtCourse>>>());
      return (result as Failure<List<TaughtCourse>>).failure;
    }

    test('maps unavailable to a NetworkFailure', () async {
      expect(
        await loadFailure(firebaseError('unavailable')),
        isA<NetworkFailure>(),
      );
    });

    test('maps other Firebase errors to an UnexpectedFailure', () async {
      final failure = await loadFailure(firebaseError('permission-denied'));

      expect(failure, isA<UnexpectedFailure>());
      expect(failure.message, 'Could not load your courses. Please try again.');
    });

    test('maps an invalid document to an UnexpectedFailure', () async {
      expect(
        await loadFailure(const FormatException('bad course')),
        isA<UnexpectedFailure>(),
      );
    });
  });

  group('scheduleLecture', () {
    Future<Result<Lecture>> schedule() {
      return repository.scheduleLecture(
        course: tCourse,
        professorId: 'prof-1',
        professorName: 'Ana Horvat',
        title: 'Introduction to Flutter',
        room: 'Amphi Turing',
        startTime: tStart,
        endTime: tEnd,
      );
    }

    test('writes the lecture and returns it with its new id', () async {
      when(() => dataSource.createLecture(any())).thenAnswer(
        (invocation) async => LectureModel.fromMap(
          'lecture-1',
          (invocation.positionalArguments.single as LectureModel).toMap(),
        ),
      );

      final result = await schedule();

      expect(result, Success(tLecture));
      final written =
          verify(() => dataSource.createLecture(captureAny())).captured.single
              as LectureModel;
      expect(written.toMap(), {
        'courseId': 'course-1',
        'courseCode': 'CS302',
        'courseName': 'Mobile Application Development',
        'professorId': 'prof-1',
        'professorName': 'Ana Horvat',
        'title': 'Introduction to Flutter',
        'room': 'Amphi Turing',
        'startTime': Timestamp.fromDate(tStart),
        'endTime': Timestamp.fromDate(tEnd),
        'status': 'scheduled',
      });
    });

    Future<AppFailure> scheduleFailure(Object error) async {
      when(() => dataSource.createLecture(any())).thenThrow(error);
      final result = await schedule();
      expect(result, isA<Failure<Lecture>>());
      return (result as Failure<Lecture>).failure;
    }

    test('maps permission-denied to a NotCourseProfessorFailure', () async {
      expect(
        await scheduleFailure(firebaseError('permission-denied')),
        isA<NotCourseProfessorFailure>(),
      );
    });

    test('maps unavailable to a NetworkFailure', () async {
      expect(
        await scheduleFailure(firebaseError('unavailable')),
        isA<NetworkFailure>(),
      );
    });

    test('maps any other error to an UnexpectedFailure', () async {
      final error = Exception('boom');

      final failure = await scheduleFailure(error);

      expect(failure, isA<UnexpectedFailure>());
      expect((failure as UnexpectedFailure).cause, same(error));
    });
  });
}
