import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/domain/entities/geo_location.dart';
import 'package:uniconnect/features/attendance/domain/entities/geofence.dart';
import 'package:uniconnect/features/attendance/domain/failures/check_in_location_failures.dart';
import 'package:uniconnect/features/attendance/domain/usecases/get_location_access.dart';
import 'package:uniconnect/features/attendance/domain/usecases/open_location_settings.dart';
import 'package:uniconnect/features/attendance/domain/usecases/verify_check_in_location.dart';

part 'check_in_location_state.dart';

/// Location step of a check-in (SCRUM-40): explanation, system permission
/// request, then comparison of the position with the faculty area.
class CheckInLocationCubit extends Cubit<CheckInLocationState> {
  CheckInLocationCubit({
    required GetLocationAccess getLocationAccess,
    required VerifyCheckInLocation verifyCheckInLocation,
    required OpenLocationSettings openLocationSettings,
    required Geofence area,
  }) : _getLocationAccess = getLocationAccess,
       _verifyCheckInLocation = verifyCheckInLocation,
       _openLocationSettings = openLocationSettings,
       _area = area,
       super(const CheckInLocationChecking());

  final GetLocationAccess _getLocationAccess;
  final VerifyCheckInLocation _verifyCheckInLocation;
  final OpenLocationSettings _openLocationSettings;
  final Geofence _area;

  /// Never shows the system request: without the permission, the explanation
  /// comes first.
  Future<void> start() => _run(request: false);

  /// The student has read the explanation and agrees to share the location.
  Future<void> requestPermission() => _run(request: true);

  /// The student has already read the explanation: if the permission is still
  /// missing, the system may ask for it again.
  Future<void> retry() => _run(request: true);

  Future<void> openSettings(LocationSettingsTarget target) async {
    await _openLocationSettings(target);
  }

  Future<void> _run({required bool request}) async {
    emit(const CheckInLocationChecking());
    final access = await _getLocationAccess(
      GetLocationAccessParams(request: request),
    );
    if (isClosed) return;
    if (access case Failure(:final failure)) {
      emit(
        !request && failure is LocationPermissionDeniedFailure
            ? const CheckInLocationExplanation()
            : CheckInLocationRefused(failure),
      );
      return;
    }

    final result = await _verifyCheckInLocation(_area);
    if (isClosed) return;
    emit(switch (result) {
      Success(value: final location) => CheckInLocationVerified(location),
      Failure(:final failure) => CheckInLocationRefused(failure),
    });
  }
}
