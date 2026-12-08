import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/features/timetable/data/datasources/timetable_data_source.dart';
import 'package:uniconnect/features/timetable/data/models/lecture_model.dart';

import '../../fixtures.dart';
import '../lecture_documents.dart';

// The Firestore queries themselves need a backend; these tests cover how the
// course ids are split into queries and how their results are merged.
void main() {
  group('chunk', () {
    test('a student without courses needs no query', () {
      expect(
        FirestoreTimetableDataSource.chunk(
          <String>[],
          FirestoreTimetableDataSource.maxCoursesPerQuery,
        ),
        isEmpty,
      );
    });

    test('up to 10 courses fit in one query', () {
      final ids = [for (var i = 0; i < 10; i++) 'c$i'];

      expect(
        FirestoreTimetableDataSource.chunk(
          ids,
          FirestoreTimetableDataSource.maxCoursesPerQuery,
        ),
        [ids],
      );
    });

    test('more courses are split into queries of at most 10, in order', () {
      final ids = [for (var i = 0; i < 25; i++) 'c$i'];

      final chunks = FirestoreTimetableDataSource.chunk(
        ids,
        FirestoreTimetableDataSource.maxCoursesPerQuery,
      );

      expect([for (final chunk in chunks) chunk.length], [10, 10, 5]);
      expect(chunks.expand((chunk) => chunk), ids);
    });
  });

  group('mergeByStartTime', () {
    test('merges the queries and sorts the lectures by start time', () {
      final merged = FirestoreTimetableDataSource.mergeByStartTime([
        [lectureModel(tMobileLecture), lectureModel(tCancelledLecture)],
        [lectureModel(tMovedLecture)],
      ]);

      expect(
        [for (final model in merged) model.id],
        [tMobileLecture.id, tMovedLecture.id, tCancelledLecture.id],
      );
    });

    test('lectures starting at the same time are sorted by id', () {
      final document = lectureDocument(tMobileLecture);

      final merged = FirestoreTimetableDataSource.mergeByStartTime([
        [LectureModel.fromMap('b', document)],
        [LectureModel.fromMap('a', document)],
      ]);

      expect([for (final model in merged) model.id], ['a', 'b']);
    });

    test('no query gives no lecture', () {
      expect(FirestoreTimetableDataSource.mergeByStartTime([]), isEmpty);
    });
  });
}
