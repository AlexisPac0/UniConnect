import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect/features/timetable/data/models/lecture_model.dart';
import 'package:uniconnect/features/timetable/data/models/taught_course_model.dart';

/// Low-level access to the lectures. Implementations may throw, in
/// particular a [FirebaseException].
abstract interface class LectureDataSource {
  /// The lectures of [studentId], sorted by start time.
  Future<List<LectureModel>> getStudentLectures(String studentId);

  /// The lectures of [professorId], sorted by start time.
  Future<List<LectureModel>> getProfessorLectures(String professorId);

  /// The courses whose `professorIds` contain [professorId], sorted by code.
  Future<List<TaughtCourseModel>> getTaughtCourses(String professorId);

  /// Writes [lecture] in a new document and returns it with the new id.
  /// The id of [lecture] is ignored.
  Future<LectureModel> createLecture(LectureModel lecture);

  /// Updates the mutable fields of an existing lecture.
  Future<LectureModel> updateLecture(LectureModel lecture);
}

/// [LectureDataSource] on the Firestore collections `courses`, `enrolments`,
/// and `lectures`.
class FirestoreLectureDataSource implements LectureDataSource {
  const FirestoreLectureDataSource(this._firestore);

  static const String courses = 'courses';
  static const String enrolments = 'enrolments';
  static const String lectures = 'lectures';
  static const int maxCoursesPerQuery = 10;

  final FirebaseFirestore _firestore;

  @override
  Future<List<LectureModel>> getStudentLectures(String studentId) async {
    final snapshot = await _firestore
        .collection(enrolments)
        .where('studentId', isEqualTo: studentId)
        .get();
    final courseIds = <String>{};
    for (final document in snapshot.docs) {
      final courseId = document.data()['courseId'];
      if (courseId is! String) {
        throw FormatException('Invalid enrolment "${document.id}"');
      }
      courseIds.add(courseId);
    }
    final batches = await Future.wait([
      for (final ids in _chunks(courseIds.toList(), maxCoursesPerQuery))
        _lecturesForCourses(ids),
    ]);
    return _mergeByStartTime(batches);
  }

  @override
  Future<List<LectureModel>> getProfessorLectures(String professorId) async {
    final snapshot = await _firestore
        .collection(lectures)
        .where('professorId', isEqualTo: professorId)
        .orderBy('startTime')
        .get();
    return [
      for (final document in snapshot.docs)
        LectureModel.fromMap(document.id, document.data()),
    ];
  }

  /// Sorted here: ordering an `array-contains` query in Firestore would need
  /// a composite index, and a professor teaches only a few courses.
  @override
  Future<List<TaughtCourseModel>> getTaughtCourses(String professorId) async {
    final snapshot = await _firestore
        .collection(courses)
        .where('professorIds', arrayContains: professorId)
        .get();
    return [
      for (final document in snapshot.docs)
        TaughtCourseModel.fromMap(document.id, document.data()),
    ]..sort((a, b) => a.code.compareTo(b.code));
  }

  @override
  Future<LectureModel> createLecture(LectureModel lecture) async {
    final reference = _firestore.collection(lectures).doc();
    final fields = lecture.toMap();
    final now = FieldValue.serverTimestamp();
    await reference.set({
      'id': reference.id,
      ...fields,
      'createdAt': now,
      'updatedAt': now,
    });
    // The server timestamps are not known yet: they stay null.
    return LectureModel.fromMap(reference.id, fields);
  }

  @override
  Future<LectureModel> updateLecture(LectureModel lecture) async {
    final previous = lecture.previousDetails;
    await _firestore.collection(lectures).doc(lecture.id).update({
      'room': lecture.room,
      'startTime': Timestamp.fromDate(lecture.startTime),
      'endTime': Timestamp.fromDate(lecture.endTime),
      'status': lecture.status.name,
      'cancellationReason': lecture.cancellationReason ?? FieldValue.delete(),
      'previousDetails': previous == null
          ? FieldValue.delete()
          : {
              'room': previous.room,
              'startTime': Timestamp.fromDate(previous.startTime),
              'endTime': Timestamp.fromDate(previous.endTime),
            },
      'updatedAt': FieldValue.serverTimestamp(),
    });
    final updated = await _firestore.collection(lectures).doc(lecture.id).get();
    final data = updated.data();
    if (!updated.exists || data == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'not-found',
        message: 'Lecture ${lecture.id} was not found after updating.',
      );
    }
    return LectureModel.fromMap(updated.id, data);
  }

  Future<List<LectureModel>> _lecturesForCourses(List<String> courseIds) async {
    if (courseIds.isEmpty) return const [];
    final snapshot = await _firestore
        .collection(lectures)
        .where('courseId', whereIn: courseIds)
        .orderBy('startTime')
        .get();
    return [
      for (final document in snapshot.docs)
        LectureModel.fromMap(document.id, document.data()),
    ];
  }

  static List<List<T>> _chunks<T>(List<T> items, int size) => [
    for (var start = 0; start < items.length; start += size)
      items.sublist(start, (start + size).clamp(0, items.length)),
  ];

  static List<LectureModel> _mergeByStartTime(
    Iterable<List<LectureModel>> batches,
  ) {
    return [for (final batch in batches) ...batch]..sort((a, b) {
      final byTime = a.startTime.compareTo(b.startTime);
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });
  }
}
