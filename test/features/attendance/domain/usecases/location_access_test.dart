import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/domain/failures/check_in_location_failures.dart';
import 'package:uniconnect/features/attendance/domain/repositories/location_repository.dart';
import 'package:uniconnect/features/attendance/domain/usecases/get_location_access.dart';
import 'package:uniconnect/features/attendance/domain/usecases/open_location_settings.dart';

class MockLocationRepository extends Mock implements LocationRepository {}

void main() {
  late MockLocationRepository repository;

  setUp(() {
    repository = MockLocationRepository();
    when(repository.checkAccess).thenAnswer((_) async => const Success(null));
    when(repository.requestAccess).thenAnswer(
      (_) async => const Failure(LocationPermissionBlockedFailure()),
    );
    when(repository.openAppSettings).thenAnswer((_) async {});
    when(repository.openLocationSettings).thenAnswer((_) async {});
  });

  test('checks the access without a system request', () async {
    final result = await GetLocationAccess(repository)(
      const GetLocationAccessParams(request: false),
    );

    expect(result, const Success<void>(null));
    verifyNever(repository.requestAccess);
  });

  test('requests the permission when asked to', () async {
    final result = await GetLocationAccess(repository)(
      const GetLocationAccessParams(request: true),
    );

    expect(result, const Failure<void>(LocationPermissionBlockedFailure()));
    verifyNever(repository.checkAccess);
  });

  test('opens the settings of the app or of the device', () async {
    final openSettings = OpenLocationSettings(repository);

    await openSettings(LocationSettingsTarget.app);
    verify(repository.openAppSettings).called(1);
    verifyNever(repository.openLocationSettings);

    await openSettings(LocationSettingsTarget.device);
    verify(repository.openLocationSettings).called(1);
  });
}
