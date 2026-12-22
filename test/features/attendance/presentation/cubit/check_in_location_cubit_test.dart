import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/domain/entities/geo_location.dart';
import 'package:uniconnect/features/attendance/domain/failures/check_in_location_failures.dart';
import 'package:uniconnect/features/attendance/domain/repositories/location_repository.dart';
import 'package:uniconnect/features/attendance/domain/usecases/get_location_access.dart';
import 'package:uniconnect/features/attendance/domain/usecases/open_location_settings.dart';
import 'package:uniconnect/features/attendance/domain/usecases/verify_check_in_location.dart';
import 'package:uniconnect/features/attendance/presentation/cubit/check_in_location_cubit.dart';

import '../../fixtures.dart';

class MockLocationRepository extends Mock implements LocationRepository {}

void main() {
  const inside = GeoLocation(
    latitude: 45.8150,
    longitude: 15.9819,
    accuracyMeters: 10,
  );

  late MockLocationRepository repository;

  setUp(() {
    repository = MockLocationRepository();
    when(repository.checkAccess).thenAnswer((_) async => const Success(null));
    when(repository.requestAccess).thenAnswer((_) async => const Success(null));
    when(
      repository.getCurrentLocation,
    ).thenAnswer((_) async => const Success(inside));
    when(repository.openAppSettings).thenAnswer((_) async {});
  });

  CheckInLocationCubit build() => CheckInLocationCubit(
    getLocationAccess: GetLocationAccess(repository),
    verifyCheckInLocation: VerifyCheckInLocation(repository),
    openLocationSettings: OpenLocationSettings(repository),
    area: tGeofence,
  );

  blocTest<CheckInLocationCubit, CheckInLocationState>(
    'verifies the position at once when the permission is granted',
    build: build,
    act: (cubit) => cubit.start(),
    expect: () => const [
      CheckInLocationChecking(),
      CheckInLocationVerified(inside),
    ],
    verify: (_) => verifyNever(repository.requestAccess),
  );

  blocTest<CheckInLocationCubit, CheckInLocationState>(
    'explains before the system request when the permission is missing',
    setUp: () => when(
      repository.checkAccess,
    ).thenAnswer((_) async => const Failure(LocationPermissionDeniedFailure())),
    build: build,
    act: (cubit) => cubit.start(),
    expect: () => const [
      CheckInLocationChecking(),
      CheckInLocationExplanation(),
    ],
    verify: (_) {
      verifyNever(repository.requestAccess);
      verifyNever(repository.getCurrentLocation);
    },
  );

  blocTest<CheckInLocationCubit, CheckInLocationState>(
    'requests the permission after the explanation',
    build: build,
    seed: () => const CheckInLocationExplanation(),
    act: (cubit) => cubit.requestPermission(),
    expect: () => const [
      CheckInLocationChecking(),
      CheckInLocationVerified(inside),
    ],
    verify: (_) => verify(repository.requestAccess).called(1),
  );

  for (final failure in <AppFailure>[
    const LocationPermissionDeniedFailure(),
    const LocationPermissionBlockedFailure(),
    const ApproximateLocationFailure(),
    const LocationDisabledFailure(),
  ]) {
    blocTest<CheckInLocationCubit, CheckInLocationState>(
      'refuses on ${failure.runtimeType} without reading the position',
      setUp: () => when(
        repository.requestAccess,
      ).thenAnswer((_) async => Failure(failure)),
      build: build,
      act: (cubit) => cubit.requestPermission(),
      expect: () => [
        const CheckInLocationChecking(),
        CheckInLocationRefused(failure),
      ],
      verify: (_) => verifyNever(repository.getCurrentLocation),
    );
  }

  blocTest<CheckInLocationCubit, CheckInLocationState>(
    'refuses a position outside the area',
    setUp: () => when(repository.getCurrentLocation).thenAnswer(
      (_) async => const Success(
        GeoLocation(latitude: 45.9, longitude: 15.9819, accuracyMeters: 10),
      ),
    ),
    build: build,
    act: (cubit) => cubit.start(),
    expect: () => [
      const CheckInLocationChecking(),
      isA<CheckInLocationRefused>().having(
        (state) => state.failure,
        'failure',
        isA<OutsideFacultyAreaFailure>(),
      ),
    ],
  );

  blocTest<CheckInLocationCubit, CheckInLocationState>(
    'can be retried after a refusal',
    build: build,
    seed: () => const CheckInLocationRefused(LocationDisabledFailure()),
    act: (cubit) => cubit.retry(),
    expect: () => const [
      CheckInLocationChecking(),
      CheckInLocationVerified(inside),
    ],
  );

  blocTest<CheckInLocationCubit, CheckInLocationState>(
    'opens the settings without changing the screen',
    build: build,
    act: (cubit) => cubit.openSettings(LocationSettingsTarget.app),
    expect: () => const <CheckInLocationState>[],
    verify: (_) => verify(repository.openAppSettings).called(1),
  );
}
