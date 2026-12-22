import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/core/config/attendance_config.dart';
import 'package:uniconnect/features/attendance/domain/entities/geofence.dart';

void main() {
  test('the default area is the FOI campus with a 250 m radius', () {
    expect(
      AttendanceConfig.facultyArea,
      const Geofence(latitude: 46.3077, longitude: 16.3381, radiusMeters: 250),
    );
  });

  test('reads the configured values', () {
    expect(
      AttendanceConfig.parseArea(
        latitude: '45.8',
        longitude: '-15.9',
        radiusMeters: '400',
      ),
      const Geofence(latitude: 45.8, longitude: -15.9, radiusMeters: 400),
    );
  });

  for (final (latitude, longitude, radius) in [
    ('north', '16', '250'),
    ('91', '16', '250'),
    ('46', '181', '250'),
    ('46', '16', '0'),
    ('46', '16', '-5'),
    ('46', '16', 'NaN'),
  ]) {
    test('rejects $latitude, $longitude, $radius m', () {
      expect(
        () => AttendanceConfig.parseArea(
          latitude: latitude,
          longitude: longitude,
          radiusMeters: radius,
        ),
        throwsFormatException,
      );
    });
  }
}
