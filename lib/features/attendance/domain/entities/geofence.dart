import 'package:equatable/equatable.dart';
import 'package:uniconnect/features/attendance/domain/entities/geo_location.dart';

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

  GeoLocation get center =>
      GeoLocation(latitude: latitude, longitude: longitude);

  bool get isValid =>
      radiusMeters.isFinite && radiusMeters > 0 && center.isValid;

  /// Distance in meters from [location] to the center of this geofence.
  double distanceFrom(GeoLocation location) => location.distanceTo(center);

  /// Whether [location] lies inside this geofence (inclusive of the boundary).
  bool contains(GeoLocation location) =>
      location.isWithinRadius(center, radiusMeters);

  @override
  List<Object?> get props => [latitude, longitude, radiusMeters];
}
