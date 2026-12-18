import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect/features/timetable/data/models/lecture_model.dart';
import 'package:uniconnect/features/timetable/domain/entities/date_range.dart';

/// Lectures read by a [TimetableDataSource], and whether they come from the
/// local cache because the server could not be reached.
typedef FetchedLectures = ({List<LectureModel> lectures, bool isFromCache});

/// Low-level access to the lectures. Implementations may throw.
abstract interface class TimetableDataSource {
  /// The lectures of the courses [studentId] is enrolled in, starting in
  /// [range], sorted by start time. Without network, the ones last
  /// synchronised on this device, if any.
  Future<FetchedLectures> getStudentLectures(String studentId, DateRange range);

  /// The lecture [lectureId], or `null` when it does not exist.
  Future<LectureModel?> getLecture(String lectureId);
}

/// [TimetableDataSource] on the Firestore collections `enrolments` and
/// `lectures` (see "Main queries" in docs/specs/firestore-data-model.md).
///
/// Security rules are not filters: each query carries the constraint that
/// the rules check (`studentId == uid` on enrolments, `courseId` on
/// lectures), otherwise Firestore rejects the whole query.
///
/// Throws a `FirebaseException` on backend errors and a [FormatException]
/// when a document is invalid.
class FirestoreTimetableDataSource implements TimetableDataSource {
  const FirestoreTimetableDataSource(this._firestore);

  static const String enrolments = 'enrolments';
  static const String lectures = 'lectures';

  /// Most course ids in one `whereIn` filter.
  ///
  /// Firestore accepts 30, but the security rules check each value with an
  /// `exists()` on the enrolment, and allow at most 10 such calls per query
  /// (see firestore-tests/firestore.rules.test.mjs).
  static const int maxCoursesPerQuery = 10;

  final FirebaseFirestore _firestore;

  /// Two steps:
  /// 1. the enrolments `where studentId == uid` give the course ids;
  /// 2. the lectures `where courseId in [...]` and `startTime` in [range],
  ///    ordered by `startTime`, with one query per [maxCoursesPerQuery]
  ///    courses, run in parallel and merged.
  ///
  /// Step 2 uses the composite index `lectures (courseId, startTime)` of
  /// firestore.indexes.json.
  ///
  /// Both steps read the same source, see [serverThenCache].
  @override
  Future<FetchedLectures> getStudentLectures(
    String studentId,
    DateRange range,
  ) {
    return serverThenCache((source) async {
      final options = GetOptions(source: source);
      final courseIds = await _enrolledCourseIds(studentId, options);
      final batches = await Future.wait([
        for (final ids in chunk(courseIds, maxCoursesPerQuery))
          _lecturesOf(ids, range, options),
      ]);
      return mergeByStartTime(batches);
    });
  }

  @override
  Future<LectureModel?> getLecture(String lectureId) async {
    final snapshot = await _firestore.collection(lectures).doc(lectureId).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) return null;
    return LectureModel.fromMap(snapshot.id, data);
  }

  Future<List<String>> _enrolledCourseIds(
    String studentId,
    GetOptions options,
  ) async {
    final snapshot = await _firestore
        .collection(enrolments)
        .where('studentId', isEqualTo: studentId)
        .get(options);
    final courseIds = <String>{};
    for (final document in snapshot.docs) {
      final courseId = document.data()['courseId'];
      if (courseId is! String) {
        throw FormatException('Invalid enrolment "${document.id}"');
      }
      courseIds.add(courseId);
    }
    return courseIds.toList();
  }

  Future<List<LectureModel>> _lecturesOf(
    List<String> courseIds,
    DateRange range,
    GetOptions options,
  ) async {
    final snapshot = await _firestore
        .collection(lectures)
        .where('courseId', whereIn: courseIds)
        .where(
          'startTime',
          isGreaterThanOrEqualTo: Timestamp.fromDate(range.start),
        )
        .where('startTime', isLessThan: Timestamp.fromDate(range.end))
        .orderBy('startTime')
        .get(options);
    return [
      for (final document in snapshot.docs)
        LectureModel.fromMap(document.id, document.data()),
    ];
  }

  /// Runs [read] on the server, then on the local cache if the server is
  /// `unavailable`. The server is asked explicitly, because the default
  /// source does not tell reliably whether its answer is up to date.
  ///
  /// An empty cache rethrows the error of the server: a period that was
  /// never synchronised cannot be told from a period without lectures.
  static Future<FetchedLectures> serverThenCache(
    Future<List<LectureModel>> Function(Source source) read,
  ) async {
    try {
      return (lectures: await read(Source.server), isFromCache: false);
    } on FirebaseException catch (error) {
      if (error.code != 'unavailable') rethrow;
      final cached = await read(Source.cache);
      if (cached.isEmpty) rethrow;
      return (lectures: cached, isFromCache: true);
    }
  }

  /// Splits [items] into lists of at most [size] items, in order. No list
  /// when [items] is empty, so a student without courses costs no query.
  static List<List<T>> chunk<T>(List<T> items, int size) {
    return [
      for (var start = 0; start < items.length; start += size)
        items.sublist(start, (start + size).clamp(0, items.length)),
    ];
  }

  /// Merges the results of several queries, sorted by start time, then by
  /// id so that the order is stable.
  static List<LectureModel> mergeByStartTime(
    Iterable<List<LectureModel>> batches,
  ) {
    return [for (final batch in batches) ...batch]..sort((a, b) {
      final byTime = a.startTime.compareTo(b.startTime);
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });
  }
}
