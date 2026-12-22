import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/domain/entities/geo_location.dart';
import 'package:uniconnect/features/attendance/domain/entities/geofence.dart';
import 'package:uniconnect/features/attendance/domain/failures/check_in_location_failures.dart';
import 'package:uniconnect/features/attendance/domain/repositories/location_repository.dart';
import 'package:uniconnect/features/attendance/domain/usecases/verify_check_in_location.dart';

class MockLocationRepository extends Mock implements LocationRepository {}

void main() {
  const center = GeoLocation(latitude: 46.3077, longitude: 16.3381);

  late MockLocationRepository repository;
  late VerifyCheckInLocation useCase;

  setUp(() {
    repository = MockLocationRepository();
    useCase = VerifyCheckInLocation(repository);
  });

  Geofence area(double radiusMeters) => Geofence(
    latitude: center.latitude,
    longitude: center.longitude,
    radiusMeters: radiusMeters,
  );

  /// 0.001 degree of latitude is about 111 m.
  GeoLocation north(double degrees, {double? accuracy = 10}) => GeoLocation(
    latitude: center.latitude + degrees,
    longitude: center.longitude,
    accuracyMeters: accuracy,
  );

  void stubLocation(GeoLocation location) {
    when(
      repository.getCurrentLocation,
    ).thenAnswer((_) async => Success(location));
  }

  test('accepts a position inside the area', () async {
    final location = north(0.001);
    stubLocation(location);

    expect(await useCase(area(250)), Success(location));
  });

  test('refuses a position outside, with the distance and radius', () async {
    stubLocation(north(0.005));

    final result = await useCase(area(250));

    final failure =
        (result as Failure<GeoLocation>).failure as OutsideFacultyAreaFailure;
    expect(failure.distanceMeters, closeTo(556, 1));
    expect(failure.radiusMeters, 250);
  });

  test('accepts a position exactly on the boundary', () async {
    final location = north(0.002);
    stubLocation(location);
    final distance = location.distanceTo(center);

    expect(await useCase(area(distance)), Success(location));
    expect(
      await useCase(area(distance - 0.01)),
      isA<Failure<GeoLocation>>().having(
        (result) => result.failure,
        'failure',
        isA<OutsideFacultyAreaFailure>(),
      ),
    );
  });

  test('the same position depends on the configured radius', () async {
    final location = north(0.003); // About 334 m.
    stubLocation(location);

    expect((await useCase(area(250))).isFailure, isTrue);
    expect(await useCase(area(400)), Success(location));
  });

  test('refuses a margin of error larger than the radius', () async {
    stubLocation(north(0, accuracy: 251));
    expect(
      await useCase(area(250)),
      const Failure<GeoLocation>(
        InaccurateLocationFailure(accuracyMeters: 251, radiusMeters: 250),
      ),
    );

    final limit = north(0, accuracy: 250);
    stubLocation(limit);
    expect(await useCase(area(250)), Success(limit));
  });

  test('refuses an unknown accuracy', () async {
    stubLocation(north(0, accuracy: null));

    expect(
      await useCase(area(250)),
      const Failure<GeoLocation>(InaccurateLocationFailure(radiusMeters: 250)),
    );
  });

  test('refuses invalid coordinates', () async {
    stubLocation(
      const GeoLocation(
        latitude: double.nan,
        longitude: 16,
        accuracyMeters: 10,
      ),
    );

    expect(
      await useCase(area(250)),
      const Failure<GeoLocation>(LocationUnavailableFailure()),
    );
  });

  test('returns the failure to get a position', () async {
    when(
      repository.getCurrentLocation,
    ).thenAnswer((_) async => const Failure(LocationDisabledFailure()));

    expect(
      await useCase(area(250)),
      const Failure<GeoLocation>(LocationDisabledFailure()),
    );
  });
}
