import 'package:equatable/equatable.dart';
import 'package:uniconnect/features/attendance/domain/entities/geo_location.dart';

/// Result of a check-in that passed every domain business rule (SCRUM-41).
///
/// Carries the deterministic record id (`{sessionId}_{studentId}`) and the
/// computed distance from the session geofence center.
class ValidatedCheckIn extends Equatable {
  const ValidatedCheckIn({
    required this.recordId,
    required this.sessionId,
    required this.lectureId,
    required this.courseId,
    required this.studentId,
    required this.checkedInAt,
    required this.location,
    required this.distanceMeters,
  });

  /// Composite id `{sessionId}_{studentId}` (firestore-data-model.md).
  final String recordId;
  final String sessionId;
  final String lectureId;
  final String courseId;
  final String studentId;
  final DateTime checkedInAt;
  final GeoLocation location;

  /// Distance in meters between [location] and the session geofence center.
  final double distanceMeters;

  @override
  List<Object?> get props => [
    recordId,
    sessionId,
    lectureId,
    courseId,
    studentId,
    checkedInAt,
    location,
    distanceMeters,
  ];
}
