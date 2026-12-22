import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/domain/entities/geo_location.dart';

/// Access to the location of the device, only while the app is in use.
abstract interface class LocationRepository {
  /// Whether the precise location can be read now. Never shows a system
  /// dialog.
  ///
  /// On Android a permanently denied permission is reported as simply
  /// denied: only [requestAccess] can tell them apart.
  Future<Result<void>> checkAccess();

  /// Same as [checkAccess], after showing the system permission request.
  Future<Result<void>> requestAccess();

  /// Current position of the device, never an old cached one.
  Future<Result<GeoLocation>> getCurrentLocation();

  /// Settings of the app, where a denied permission can be granted.
  Future<void> openAppSettings();

  /// Settings of the device, where the location can be turned on.
  Future<void> openLocationSettings();
}
