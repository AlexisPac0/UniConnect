import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/features/timetable/data/datasources/timetable_data_source.dart';
import 'package:uniconnect/features/timetable/data/models/lecture_model.dart';

import '../../fixtures.dart';
import '../lecture_documents.dart';

// The Firestore queries themselves need a backend; these tests cover how the
// course ids are split into queries, how their results are merged and when
// the cache replaces the server.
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

  group('serverThenCache', () {
    final unavailable = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'unavailable',
    );

    /// The sources read, in order.
    late List<Source> sources;

    setUp(() => sources = []);

    test('reads only the server when it answers', () async {
      final fetched = await FirestoreTimetableDataSource.serverThenCache((
        source,
      ) async {
        sources.add(source);
        return [lectureModel(tMobileLecture)];
      });

      expect(fetched.isFromCache, isFalse);
      expect([for (final model in fetched.lectures) model.id], ['l1']);
      expect(sources, [Source.server]);
    });

    test('an empty answer of the server is not read from the cache', () async {
      final fetched = await FirestoreTimetableDataSource.serverThenCache((
        source,
      ) async {
        sources.add(source);
        return [];
      });

      expect(fetched.isFromCache, isFalse);
      expect(fetched.lectures, isEmpty);
      expect(sources, [Source.server]);
    });

    test('reads the cache when the server is unavailable', () async {
      final fetched = await FirestoreTimetableDataSource.serverThenCache((
        source,
      ) async {
        sources.add(source);
        if (source == Source.server) throw unavailable;
        return [lectureModel(tMovedLecture)];
      });

      expect(fetched.isFromCache, isTrue);
      expect([for (final model in fetched.lectures) model.id], ['l2']);
      expect(sources, [Source.server, Source.cache]);
    });

    test('an empty cache is returned as such', () async {
      final fetched = await FirestoreTimetableDataSource.serverThenCache((
        source,
      ) async {
        if (source == Source.server) throw unavailable;
        return [];
      });

      expect(fetched.isFromCache, isTrue);
      expect(fetched.lectures, isEmpty);
    });

    test('another error is thrown without reading the cache', () async {
      final denied = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );

      await expectLater(
        FirestoreTimetableDataSource.serverThenCache((source) async {
          sources.add(source);
          throw denied;
        }),
        throwsA(same(denied)),
      );
      expect(sources, [Source.server]);
    });
  });
}
