import 'package:equatable/equatable.dart';

/// Circle around the lecture room in which students must be to check in
/// (UC11). Stored in the attendance session.
class Geofence extends Equatable {
  const Geofence({
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
  });

  final double latitude;
  final double longitude;

  /// Always > 0.
  final double radiusMeters;

  @override
  List<Object?> get props => [latitude, longitude, radiusMeters];
}
