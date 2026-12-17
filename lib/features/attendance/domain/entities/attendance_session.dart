import 'package:equatable/equatable.dart';
import 'package:uniconnect/features/attendance/domain/entities/geofence.dart';

enum AttendanceSessionStatus { open, closed }

/// Attendance taken during one lecture (UC8). While it is open, students can
/// check in by scanning its QR code; closing it stops the check-ins.
class AttendanceSession extends Equatable {
  const AttendanceSession({
    required this.id,
    required this.lectureId,
    required this.courseId,
    required this.professorId,
    required this.status,
    required this.openedAt,
    required this.tokenRotationIntervalSeconds,
    required this.geofence,
    this.closedAt,
  });

  /// Id of the Firestore document `attendance_sessions/{id}`.
  final String id;

  final String lectureId;
  final String courseId;

  /// UID of the professor who opened the session.
  final String professorId;

  final AttendanceSessionStatus status;
  final DateTime openedAt;

  /// Set once the session is closed.
  final DateTime? closedAt;

  /// How long one QR code stays valid (10 s by default).
  final int tokenRotationIntervalSeconds;

  final Geofence geofence;

  bool get isOpen => status == AttendanceSessionStatus.open;

  @override
  List<Object?> get props => [
    id,
    lectureId,
    courseId,
    professorId,
    status,
    openedAt,
    closedAt,
    tokenRotationIntervalSeconds,
    geofence,
  ];
}
