import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/entities/geofence.dart';

/// An [AttendanceSession] as stored in `attendance_sessions/{id}`
/// (see docs/specs/firestore-data-model.md). The QR secret is not here: it
/// lives in `attendance_sessions/{id}/private/secret`.
class AttendanceSessionModel {
  const AttendanceSessionModel({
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

  /// Throws a [FormatException] when a field is missing or has a wrong type.
  factory AttendanceSessionModel.fromMap(String id, Map<String, dynamic> map) {
    T read<T>(String key) {
      final value = map[key];
      if (value is T) return value;
      throw FormatException('Invalid session "$id": bad "$key" ($value)');
    }

    return AttendanceSessionModel(
      id: id,
      lectureId: read<String>('lectureId'),
      courseId: read<String>('courseId'),
      professorId: read<String>('professorId'),
      status: _parseStatus(id, map['status']),
      openedAt: read<Timestamp>('openedAt').toDate(),
      closedAt: read<Timestamp?>('closedAt')?.toDate(),
      tokenRotationIntervalSeconds: read<num>(
        'tokenRotationIntervalSeconds',
      ).toInt(),
      geofence: _parseGeofence(id, map['geofence']),
    );
  }

  final String id;
  final String lectureId;
  final String courseId;
  final String professorId;
  final AttendanceSessionStatus status;
  final DateTime openedAt;
  final DateTime? closedAt;
  final int tokenRotationIntervalSeconds;
  final Geofence geofence;

  static Map<String, dynamic> geofenceToMap(Geofence geofence) {
    return {
      'latitude': geofence.latitude,
      'longitude': geofence.longitude,
      'radiusMeters': geofence.radiusMeters,
    };
  }

  static AttendanceSessionStatus _parseStatus(String id, Object? value) {
    return switch (value) {
      'open' => AttendanceSessionStatus.open,
      'closed' => AttendanceSessionStatus.closed,
      _ => throw FormatException('Invalid session "$id": bad status ($value)'),
    };
  }

  static Geofence _parseGeofence(String id, Object? value) {
    if (value case {
      'latitude': final num latitude,
      'longitude': final num longitude,
      'radiusMeters': final num radiusMeters,
    }) {
      return Geofence(
        latitude: latitude.toDouble(),
        longitude: longitude.toDouble(),
        radiusMeters: radiusMeters.toDouble(),
      );
    }
    throw FormatException('Invalid session "$id": bad geofence ($value)');
  }

  AttendanceSession toEntity() {
    return AttendanceSession(
      id: id,
      lectureId: lectureId,
      courseId: courseId,
      professorId: professorId,
      status: status,
      openedAt: openedAt,
      closedAt: closedAt,
      tokenRotationIntervalSeconds: tokenRotationIntervalSeconds,
      geofence: geofence,
    );
  }
}
