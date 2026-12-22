import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/data/repositories/location_repository_impl.dart';
import 'package:uniconnect/features/attendance/domain/entities/geo_location.dart';
import 'package:uniconnect/features/attendance/domain/failures/check_in_location_failures.dart';

class MockGeolocator extends Mock implements GeolocatorPlatform {}

void main() {
  final now = DateTime.utc(2026, 12, 17, 10);

  late MockGeolocator geolocator;
  late LocationRepositoryImpl repository;

  setUp(() {
    geolocator = MockGeolocator();
    repository = LocationRepositoryImpl(
      geolocator,
      clock: () => now,
      retryDelay: Duration.zero,
    );
    when(
      geolocator.checkPermission,
    ).thenAnswer((_) async => LocationPermission.whileInUse);
    when(
      geolocator.requestPermission,
    ).thenAnswer((_) async => LocationPermission.whileInUse);
    when(geolocator.isLocationServiceEnabled).thenAnswer((_) async => true);
    when(
      geolocator.getLocationAccuracy,
    ).thenAnswer((_) async => LocationAccuracyStatus.precise);
  });

  Position position({Duration age = Duration.zero, double accuracy = 12}) =>
      Position(
        latitude: 46.3077,
        longitude: 16.3381,
        timestamp: now.subtract(age),
        accuracy: accuracy,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );

  Future<Position> getPosition() => geolocator.getCurrentPosition(
    locationSettings: any(named: 'locationSettings'),
  );

  group('access', () {
    test('is granted with a precise location', () async {
      expect(await repository.checkAccess(), const Success<void>(null));
      verifyNever(geolocator.requestPermission);
    });

    final permissions = <LocationPermission, AppFailure>{
      LocationPermission.denied: const LocationPermissionDeniedFailure(),
      LocationPermission.deniedForever:
          const LocationPermissionBlockedFailure(),
      LocationPermission.unableToDetermine: const LocationUnavailableFailure(),
    };
    permissions.forEach((permission, failure) {
      test('fails when the request returns ${permission.name}', () async {
        when(geolocator.requestPermission).thenAnswer((_) async => permission);

        expect(await repository.requestAccess(), Failure<void>(failure));
      });
    });

    test('fails when the location is turned off', () async {
      when(geolocator.isLocationServiceEnabled).thenAnswer((_) async => false);

      expect(
        await repository.checkAccess(),
        const Failure<void>(LocationDisabledFailure()),
      );
    });

    test(
      'fails when the plugin reports the location off by an error',
      () async {
        when(
          geolocator.isLocationServiceEnabled,
        ).thenThrow(const LocationServiceDisabledException());

        expect(
          await repository.checkAccess(),
          const Failure<void>(LocationDisabledFailure()),
        );
      },
    );

    test('fails when only the approximate location is granted', () async {
      when(
        geolocator.getLocationAccuracy,
      ).thenAnswer((_) async => LocationAccuracyStatus.reduced);

      expect(
        await repository.checkAccess(),
        const Failure<void>(ApproximateLocationFailure()),
      );
    });

    test('never throws', () async {
      when(geolocator.checkPermission).thenThrow(Exception('plugin'));

      expect(
        await repository.checkAccess(),
        const Failure<void>(LocationUnavailableFailure()),
      );
    });
  });

  group('current location', () {
    test('returns a recent position, asked with a time limit', () async {
      when(getPosition).thenAnswer((_) async => position());

      expect(
        await repository.getCurrentLocation(),
        const Success(
          GeoLocation(
            latitude: 46.3077,
            longitude: 16.3381,
            accuracyMeters: 12,
          ),
        ),
      );
      final settings =
          verify(
                () => geolocator.getCurrentPosition(
                  locationSettings: captureAny(named: 'locationSettings'),
                ),
              ).captured.single
              as LocationSettings;
      expect(settings.accuracy, LocationAccuracy.high);
      expect(settings.timeLimit, LocationRepositoryImpl.timeLimit);
    });

    test('an accuracy of 0 means unknown', () async {
      when(getPosition).thenAnswer((_) async => position(accuracy: 0));

      final result = await repository.getCurrentLocation();

      expect((result as Success<GeoLocation>).value.accuracyMeters, isNull);
    });

    test('replaces an old cached position by a recent one', () async {
      final positions = [
        position(age: const Duration(minutes: 5), accuracy: 99),
        position(),
      ];
      when(getPosition).thenAnswer((_) async => positions.removeAt(0));

      final result = await repository.getCurrentLocation();

      expect((result as Success<GeoLocation>).value.accuracyMeters, 12);
    });

    test('fails when only old positions are available', () async {
      when(
        getPosition,
      ).thenAnswer((_) async => position(age: const Duration(minutes: 5)));

      expect(
        await repository.getCurrentLocation(),
        const Failure<GeoLocation>(LocationUnavailableFailure()),
      );
      verify(getPosition).called(3);
    });

    final errors = <Object, AppFailure>{
      TimeoutException('gps'): const LocationUnavailableFailure(),
      const LocationServiceDisabledException(): const LocationDisabledFailure(),
      const PermissionDeniedException('no'):
          const LocationPermissionDeniedFailure(),
      const PositionUpdateException('gps'): const LocationUnavailableFailure(),
    };
    errors.forEach((error, failure) {
      test('turns a ${error.runtimeType} into a failure', () async {
        when(getPosition).thenAnswer((_) async => throw error);

        expect(
          await repository.getCurrentLocation(),
          Failure<GeoLocation>(failure),
        );
      });
    });
  });

  test('opens the settings', () async {
    when(geolocator.openAppSettings).thenAnswer((_) async => true);
    when(geolocator.openLocationSettings).thenAnswer((_) async => true);

    await repository.openAppSettings();
    await repository.openLocationSettings();

    verify(geolocator.openAppSettings).called(1);
    verify(geolocator.openLocationSettings).called(1);
  });
}
