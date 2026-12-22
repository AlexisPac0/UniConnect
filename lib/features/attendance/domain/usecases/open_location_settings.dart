import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/attendance/domain/repositories/location_repository.dart';

enum LocationSettingsTarget {
  /// Permissions of the app.
  app,

  /// Location switch of the device.
  device,
}

/// Opens the system settings that unblock the location (SCRUM-40).
class OpenLocationSettings extends UseCase<void, LocationSettingsTarget> {
  const OpenLocationSettings(this._repository);

  final LocationRepository _repository;

  @override
  Future<Result<void>> call(LocationSettingsTarget params) async {
    await switch (params) {
      LocationSettingsTarget.app => _repository.openAppSettings(),
      LocationSettingsTarget.device => _repository.openLocationSettings(),
    };
    return const Success(null);
  }
}
