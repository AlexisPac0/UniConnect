part of 'check_in_location_cubit.dart';

sealed class CheckInLocationState extends Equatable {
  const CheckInLocationState();

  @override
  List<Object?> get props => [];
}

/// The permission or the position is being read.
final class CheckInLocationChecking extends CheckInLocationState {
  const CheckInLocationChecking();
}

/// Explains why the location is needed, before the system request.
final class CheckInLocationExplanation extends CheckInLocationState {
  const CheckInLocationExplanation();
}

/// The check-in cannot go on.
final class CheckInLocationRefused extends CheckInLocationState {
  const CheckInLocationRefused(this.failure);

  final AppFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The student is in the faculty area.
final class CheckInLocationVerified extends CheckInLocationState {
  const CheckInLocationVerified(this.location);

  final GeoLocation location;

  @override
  List<Object?> get props => [location];
}
