import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// Geographic coordinates reported by a device or defining a geofence center.
class GeoLocation extends Equatable {
  const GeoLocation({
    required this.latitude,
    required this.longitude,
    this.accuracyMeters,
  });

  /// Mean Earth radius in meters used by the Haversine distance formula.
  static const double earthRadiusMeters = 6371000.0;

  final double latitude;
  final double longitude;

  /// Optional horizontal GPS accuracy in meters (must be >= 0 when present).
  final double? accuracyMeters;

  /// Whether coordinates are finite and within WGS84 latitude/longitude bounds.
  bool get isValid =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180 &&
      (accuracyMeters == null ||
          (accuracyMeters!.isFinite && accuracyMeters! >= 0));

  /// Great-circle distance in meters to [other] using the Haversine formula.
  double distanceTo(GeoLocation other) {
    final lat1 = _toRadians(latitude);
    final lat2 = _toRadians(other.latitude);
    final deltaLat = _toRadians(other.latitude - latitude);
    final deltaLng = _toRadians(other.longitude - longitude);

    final sinHalfLat = math.sin(deltaLat / 2);
    final sinHalfLng = math.sin(deltaLng / 2);
    final a =
        sinHalfLat * sinHalfLat +
        math.cos(lat1) * math.cos(lat2) * sinHalfLng * sinHalfLng;
    final clampedA = a.clamp(0.0, 1.0).toDouble();
    final c = 2 * math.atan2(math.sqrt(clampedA), math.sqrt(1 - clampedA));
    return earthRadiusMeters * c;
  }

  /// Whether this point lies within [radiusMeters] (inclusive) of [center].
  bool isWithinRadius(GeoLocation center, double radiusMeters) {
    if (!isValid ||
        !center.isValid ||
        !radiusMeters.isFinite ||
        radiusMeters <= 0) {
      return false;
    }
    return distanceTo(center) <= radiusMeters;
  }

  static double _toRadians(double degrees) => degrees * (math.pi / 180.0);

  @override
  List<Object?> get props => [latitude, longitude, accuracyMeters];
}
