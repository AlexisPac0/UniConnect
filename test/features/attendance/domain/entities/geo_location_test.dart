import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/features/attendance/domain/entities/geo_location.dart';
import 'package:uniconnect/features/attendance/domain/entities/geofence.dart';

void main() {
  const foiCampus = GeoLocation(latitude: 46.3077, longitude: 16.3381);

  group('GeoLocation', () {
    test('supports value equality including accuracy', () {
      const a = GeoLocation(
        latitude: 46.3077,
        longitude: 16.3381,
        accuracyMeters: 5,
      );
      const b = GeoLocation(
        latitude: 46.3077,
        longitude: 16.3381,
        accuracyMeters: 5,
      );
      const c = GeoLocation(
        latitude: 46.3077,
        longitude: 16.3381,
        accuracyMeters: 10,
      );

      expect(a, b);
      expect(a, isNot(c));
    });

    test('validates WGS84 bounds and accuracy', () {
      expect(foiCampus.isValid, isTrue);
      expect(const GeoLocation(latitude: -90, longitude: -180).isValid, isTrue);
      expect(
        const GeoLocation(
          latitude: 90,
          longitude: 180,
          accuracyMeters: 0,
        ).isValid,
        isTrue,
      );

      expect(const GeoLocation(latitude: 90.1, longitude: 0).isValid, isFalse);
      expect(const GeoLocation(latitude: -90.1, longitude: 0).isValid, isFalse);
      expect(const GeoLocation(latitude: 0, longitude: 180.1).isValid, isFalse);
      expect(
        const GeoLocation(latitude: 0, longitude: -180.1).isValid,
        isFalse,
      );
      expect(
        const GeoLocation(latitude: double.nan, longitude: 0).isValid,
        isFalse,
      );
      expect(
        const GeoLocation(latitude: 0, longitude: double.infinity).isValid,
        isFalse,
      );
      expect(
        const GeoLocation(
          latitude: 46.3077,
          longitude: 16.3381,
          accuracyMeters: -1,
        ).isValid,
        isFalse,
      );
      expect(
        const GeoLocation(
          latitude: 46.3077,
          longitude: 16.3381,
          accuracyMeters: double.nan,
        ).isValid,
        isFalse,
      );
    });

    test('computes Haversine distance accurately', () {
      expect(foiCampus.distanceTo(foiCampus), 0);

      // 1 degree of latitude on a sphere of radius 6,371,000 m is ~111,194.9 m.
      const equator = GeoLocation(latitude: 0, longitude: 0);
      const oneDegreeNorth = GeoLocation(latitude: 1, longitude: 0);
      expect(equator.distanceTo(oneDegreeNorth), closeTo(111194.9, 1));
      expect(
        equator.distanceTo(oneDegreeNorth),
        oneDegreeNorth.distanceTo(equator),
      );

      // Antipodal points stay finite (half circumference ~20,015,086.8 m).
      const antipode = GeoLocation(latitude: 0, longitude: 180);
      expect(equator.distanceTo(antipode), closeTo(20015086.8, 1));
    });

    test('checks whether a point is within a radius', () {
      // ~111 m north of FOI campus.
      const nearby = GeoLocation(latitude: 46.3087, longitude: 16.3381);
      // ~556 m north of FOI campus.
      const farAway = GeoLocation(latitude: 46.3127, longitude: 16.3381);

      expect(foiCampus.isWithinRadius(foiCampus, 250), isTrue);
      expect(nearby.isWithinRadius(foiCampus, 250), isTrue);
      expect(
        nearby.isWithinRadius(foiCampus, nearby.distanceTo(foiCampus)),
        isTrue,
      );
      expect(farAway.isWithinRadius(foiCampus, 250), isFalse);

      // Invalid radius or coordinates are always refused.
      expect(foiCampus.isWithinRadius(foiCampus, 0), isFalse);
      expect(foiCampus.isWithinRadius(foiCampus, -10), isFalse);
      expect(foiCampus.isWithinRadius(foiCampus, double.nan), isFalse);
      expect(
        const GeoLocation(
          latitude: 95,
          longitude: 0,
        ).isWithinRadius(foiCampus, 250),
        isFalse,
      );
      expect(
        foiCampus.isWithinRadius(
          const GeoLocation(latitude: 95, longitude: 0),
          250,
        ),
        isFalse,
      );
    });
  });

  group('Geofence', () {
    const geofence = Geofence(
      latitude: 46.3077,
      longitude: 16.3381,
      radiusMeters: 250,
    );

    test('exposes center, validity, distance and containment', () {
      expect(geofence.center, foiCampus);
      expect(geofence.isValid, isTrue);
      expect(geofence.distanceFrom(foiCampus), 0);
      expect(geofence.contains(foiCampus), isTrue);

      const outside = GeoLocation(latitude: 46.3127, longitude: 16.3381);
      expect(geofence.distanceFrom(outside), greaterThan(250));
      expect(geofence.contains(outside), isFalse);

      const zeroRadius = Geofence(
        latitude: 46.3077,
        longitude: 16.3381,
        radiusMeters: 0,
      );
      expect(zeroRadius.isValid, isFalse);
      expect(zeroRadius.contains(foiCampus), isFalse);
    });
  });
}
