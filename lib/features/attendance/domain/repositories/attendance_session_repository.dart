import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/entities/geofence.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';

/// Contract of the attendance sessions backend, implemented in the `data`
/// layer. Implementations never throw: every error is a `Failure`.
abstract interface class AttendanceSessionRepository {
  /// The open session of [lecture], or `null` when there is none.
  Future<Result<AttendanceSession?>> findOpenSession(Lecture lecture);

  /// Opens a new session for [lecture], together with the secret used to
  /// sign its QR codes.
  Future<Result<AttendanceSession>> openSession({
    required Lecture lecture,
    required String professorId,
    required Geofence geofence,
    required int tokenRotationIntervalSeconds,
  });

  /// Reads the private QR signing secret of an open session.
  Future<Result<String>> readSessionSecret(String sessionId);

  /// Closes [session] and returns it closed.
  Future<Result<AttendanceSession>> closeSession(AttendanceSession session);
}
