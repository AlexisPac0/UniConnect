import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect/features/timetable/data/models/lecture_model.dart';
import 'package:uniconnect/features/timetable/data/models/taught_course_model.dart';

/// Low-level access to the lectures. Implementations may throw, in
/// particular a [FirebaseException].
abstract interface class LectureDataSource {
  /// The courses whose `professorIds` contain [professorId], sorted by code.
  Future<List<TaughtCourseModel>> getTaughtCourses(String professorId);

  /// Writes [lecture] in a new document and returns it with the new id.
  /// The id of [lecture] is ignored.
  Future<LectureModel> createLecture(LectureModel lecture);
}

/// [LectureDataSource] on the Firestore collections `courses` and
/// `lectures`. The security rules only let a professor create a lecture of a
/// course they teach.
class FirestoreLectureDataSource implements LectureDataSource {
  const FirestoreLectureDataSource(this._firestore);

  static const String courses = 'courses';
  static const String lectures = 'lectures';

  final FirebaseFirestore _firestore;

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
}
