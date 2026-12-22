import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect/features/attendance/data/models/attendance_record_model.dart';
import 'package:uniconnect/features/attendance/data/models/enrolled_student_model.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_entry.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';

/// Documents of a live query, and whether the server has confirmed them.
typedef LiveDocuments<T> = ({List<T> items, bool isFromCache});

/// Low-level access to the attendance records. May throw, or emit errors, in
/// particular a [FirebaseException].
abstract interface class AttendanceRecordDataSource {
  Stream<LiveDocuments<EnrolledStudentModel>> watchStudents(String courseId);

  Stream<LiveDocuments<AttendanceRecordModel>> watchRecords(
    AttendanceSession session,
  );

  Future<void> correctRecord({
    required AttendanceSession session,
    required AttendanceEntry entry,
    required bool isPresent,
    required String professorId,
  });
}

/// [AttendanceRecordDataSource] on the Firestore collections `enrolments` and
/// `attendance_records`.
class FirestoreAttendanceRecordDataSource
    implements AttendanceRecordDataSource {
  const FirestoreAttendanceRecordDataSource(this._firestore);

  static const String enrolments = 'enrolments';
  static const String records = 'attendance_records';

  /// How long a correction may take before it fails.
  static const Duration correctionTimeout = Duration(seconds: 10);

  final FirebaseFirestore _firestore;

  @override
  Stream<LiveDocuments<EnrolledStudentModel>> watchStudents(String courseId) {
    return _watch(
      _firestore.collection(enrolments).where('courseId', isEqualTo: courseId),
      EnrolledStudentModel.fromMap,
    );
  }

  /// The query filters on `courseId`: the security rules only let the
  /// professors of the course read its records, and a query must show it.
  @override
  Stream<LiveDocuments<AttendanceRecordModel>> watchRecords(
    AttendanceSession session,
  ) {
    return _watch(
      _firestore
          .collection(records)
          .where('courseId', isEqualTo: session.courseId)
          .where('sessionId', isEqualTo: session.id),
      AttendanceRecordModel.fromMap,
    );
  }

  /// Metadata changes tell when the connection is lost or back.
  Stream<LiveDocuments<T>> _watch<T>(
    Query<Map<String, dynamic>> query,
    T Function(String id, Map<String, dynamic> data) parse,
  ) {
    return query
        .snapshots(includeMetadataChanges: true)
        .map(
          (snapshot) => (
            items: [
              for (final document in snapshot.docs)
                parse(document.id, document.data()),
            ],
            isFromCache: snapshot.metadata.isFromCache,
          ),
        );
  }

  /// A transaction rather than a plain write, for two reasons: it fails when
  /// offline instead of being queued, and a check-in arriving meanwhile is
  /// corrected (its time and location kept) instead of being replaced.
  @override
  Future<void> correctRecord({
    required AttendanceSession session,
    required AttendanceEntry entry,
    required bool isPresent,
    required String professorId,
  }) {
    final id = '${session.id}_${entry.studentId}';
    final record = _firestore.collection(records).doc(id);
    final correction = {
      'status': isPresent ? 'present' : 'absent',
      'isManualCorrection': true,
      'correctedByProfessorId': professorId,
      'correctedAt': FieldValue.serverTimestamp(),
    };

    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(record);
      if (snapshot.exists) {
        transaction.update(record, correction);
      } else {
        transaction.set(record, {
          'id': id,
          'sessionId': session.id,
          'lectureId': session.lectureId,
          'courseId': session.courseId,
          'studentId': entry.studentId,
          'studentName': entry.studentName,
          'studentEmail': entry.studentEmail,
          'checkInMethod': AttendanceRecordModel.manualMethod,
          'checkInTime': FieldValue.serverTimestamp(),
          ...correction,
        });
      }
    }, timeout: correctionTimeout);
  }
}
