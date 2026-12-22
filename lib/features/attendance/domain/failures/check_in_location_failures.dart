import 'package:uniconnect/core/error/failure.dart';

/// Why the location of a student does not allow a check-in (SCRUM-40).
sealed class CheckInLocationFailure extends AppFailure {
  const CheckInLocationFailure(super.message);
}

/// The location permission is not granted, but can still be requested.
final class LocationPermissionDeniedFailure extends CheckInLocationFailure {
  const LocationPermissionDeniedFailure()
    : super('Location permission denied.');
}

/// The system no longer shows the permission request: the permission can
/// only be granted in the settings of the app.
final class LocationPermissionBlockedFailure extends CheckInLocationFailure {
  const LocationPermissionBlockedFailure()
    : super('Location permission permanently denied.');
}

/// Only the approximate location is granted (about 2 km on Android).
final class ApproximateLocationFailure extends CheckInLocationFailure {
  const ApproximateLocationFailure()
    : super('Only the approximate location is granted.');
}

/// The location is turned off on the device.
final class LocationDisabledFailure extends CheckInLocationFailure {
  const LocationDisabledFailure() : super('Location services are disabled.');
}

/// No recent position could be obtained in time.
final class LocationUnavailableFailure extends CheckInLocationFailure {
  const LocationUnavailableFailure()
    : super('No recent position could be obtained.');
}

/// The margin of error of the position is unknown or larger than the radius
/// of the area, so the position proves nothing.
final class InaccurateLocationFailure extends CheckInLocationFailure {
  const InaccurateLocationFailure({
    required this.radiusMeters,
    this.accuracyMeters,
  }) : super('The position is not accurate enough.');

  final double? accuracyMeters;
  final double radiusMeters;

  @override
  List<Object?> get props => [message, accuracyMeters, radiusMeters];
}

/// The student is outside the faculty area.
final class OutsideFacultyAreaFailure extends CheckInLocationFailure {
  const OutsideFacultyAreaFailure({
    required this.distanceMeters,
    required this.radiusMeters,
  }) : super('The student is outside the faculty area.');

  /// Distance to the center of the area.
  final double distanceMeters;
  final double radiusMeters;

  @override
  List<Object?> get props => [message, distanceMeters, radiusMeters];
}
