import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect/features/attendance/data/models/attendance_session_model.dart';
import 'package:uniconnect/features/attendance/domain/entities/geofence.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';

/// Low-level access to the attendance sessions. May throw, in particular a
/// [FirebaseException].
abstract interface class AttendanceSessionDataSource {
  Future<AttendanceSessionModel?> findOpenSession(Lecture lecture);

  Future<AttendanceSessionModel> openSession({
    required Lecture lecture,
    required String professorId,
    required Geofence geofence,
    required int tokenRotationIntervalSeconds,
  });

  Future<String> readSessionSecret(String sessionId);

  Future<AttendanceSessionModel> closeSession(String sessionId);
}

/// [AttendanceSessionDataSource] on the Firestore collection
/// `attendance_sessions`.
class FirestoreAttendanceSessionDataSource
    implements AttendanceSessionDataSource {
  FirestoreAttendanceSessionDataSource(this._firestore, {Random? random})
    : _random = random ?? Random.secure();

  static const String collection = 'attendance_sessions';

  final FirebaseFirestore _firestore;
  final Random _random;

  CollectionReference<Map<String, dynamic>> get _sessions =>
      _firestore.collection(collection);

  /// The query filters on `courseId`: the security rules only let the
  /// professors of the course read its sessions, and a query must show it.
  @override
  Future<AttendanceSessionModel?> findOpenSession(Lecture lecture) async {
    final snapshot = await _sessions
        .where('lectureId', isEqualTo: lecture.id)
        .where('courseId', isEqualTo: lecture.courseId)
        .where('status', isEqualTo: 'open')
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    final document = snapshot.docs.single;
    return AttendanceSessionModel.fromMap(document.id, document.data());
  }

  /// Writes the session and its secret in one batch: the rules check the
  /// secret against the session written with it.
  @override
  Future<AttendanceSessionModel> openSession({
    required Lecture lecture,
    required String professorId,
    required Geofence geofence,
    required int tokenRotationIntervalSeconds,
  }) async {
    final session = _sessions.doc();
    final batch = _firestore.batch()
      ..set(session, {
        'id': session.id,
        'lectureId': lecture.id,
        'courseId': lecture.courseId,
        'professorId': professorId,
        'status': 'open',
        'openedAt': FieldValue.serverTimestamp(),
        'tokenRotationIntervalSeconds': tokenRotationIntervalSeconds,
        'geofence': AttendanceSessionModel.geofenceToMap(geofence),
      })
      ..set(session.collection('private').doc('secret'), {
        'sessionSecret': _newSecret(),
      });
    await batch.commit();
    return _read(session);
  }

  @override
  Future<String> readSessionSecret(String sessionId) async {
    final snapshot = await _sessions
        .doc(sessionId)
        .collection('private')
        .doc('secret')
        .get(const GetOptions(source: Source.server));
    final secret = snapshot.data()?['sessionSecret'];
    if (secret is! String ||
        !RegExp(r'^[A-Za-z0-9_-]{43}=?$').hasMatch(secret) ||
        base64Url.decode(secret).length != 32) {
      throw StateError('Invalid attendance session secret');
    }
    return secret;
  }

  @override
  Future<AttendanceSessionModel> closeSession(String sessionId) async {
    final session = _sessions.doc(sessionId);
    await session.update({
      'status': 'closed',
      'closedAt': FieldValue.serverTimestamp(),
    });
    return _read(session);
  }

  Future<AttendanceSessionModel> _read(
    DocumentReference<Map<String, dynamic>> session,
  ) async {
    final snapshot = await session.get();
    final data = snapshot.data();
    if (data == null) {
      throw StateError('Attendance session ${session.id} is missing.');
    }
    return AttendanceSessionModel.fromMap(snapshot.id, data);
  }

  /// 256 random bits, used to sign the QR codes of the session (SCRUM-38).
  String _newSecret() {
    final bytes = List<int>.generate(32, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes);
  }
}
