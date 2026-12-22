import 'package:uniconnect/features/attendance/domain/entities/geofence.dart';

/// Faculty area in which students must be to check in (UC11, SCRUM-40).
///
/// The defaults are the FOI Varaždin campus (Pavlinska 2), as in
/// firestore-data-model.md. A build can change them:
///
/// ```bash
/// flutter run --dart-define=CHECK_IN_RADIUS_METERS=400
/// ```
abstract final class AttendanceConfig {
  static const String _latitude = String.fromEnvironment(
    'FACULTY_LATITUDE',
    defaultValue: '46.3077',
  );
  static const String _longitude = String.fromEnvironment(
    'FACULTY_LONGITUDE',
    defaultValue: '16.3381',
  );
  static const String _radiusMeters = String.fromEnvironment(
    'CHECK_IN_RADIUS_METERS',
    defaultValue: '250',
  );

  static final Geofence facultyArea = parseArea(
    latitude: _latitude,
    longitude: _longitude,
    radiusMeters: _radiusMeters,
  );

  /// Throws a [FormatException] when the values are not a valid area: a
  /// wrong configuration must not silently accept or refuse everyone.
  static Geofence parseArea({
    required String latitude,
    required String longitude,
    required String radiusMeters,
  }) {
    final area = Geofence(
      latitude: double.parse(latitude),
      longitude: double.parse(longitude),
      radiusMeters: double.parse(radiusMeters),
    );
    if (!area.isValid) {
      throw FormatException(
        'Invalid faculty area: $latitude, $longitude, $radiusMeters m',
      );
    }
    return area;
  }
}
