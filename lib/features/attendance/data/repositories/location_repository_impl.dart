import 'package:geolocator/geolocator.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/domain/entities/geo_location.dart';
import 'package:uniconnect/features/attendance/domain/failures/check_in_location_failures.dart';
import 'package:uniconnect/features/attendance/domain/repositories/location_repository.dart';

/// [LocationRepository] backed by geolocator.
class LocationRepositoryImpl implements LocationRepository {
  LocationRepositoryImpl(
    this._geolocator, {
    DateTime Function()? clock,
    this.retryDelay = const Duration(seconds: 1),
  }) : _clock = clock ?? DateTime.now;

  static const Duration timeLimit = Duration(seconds: 15);
  static const Duration maxAge = Duration(minutes: 1);
  static const int _maxAttempts = 3;

  final GeolocatorPlatform _geolocator;
  final DateTime Function() _clock;

  /// Time left to the device to replace an old position.
  final Duration retryDelay;

  @override
  Future<Result<void>> checkAccess() => _access(_geolocator.checkPermission);

  @override
  Future<Result<void>> requestAccess() =>
      _access(_geolocator.requestPermission);

  Future<Result<void>> _access(
    Future<LocationPermission> Function() readPermission,
  ) async {
    try {
      switch (await readPermission()) {
        case LocationPermission.denied:
          return const Failure(LocationPermissionDeniedFailure());
        case LocationPermission.deniedForever:
          return const Failure(LocationPermissionBlockedFailure());
        case LocationPermission.unableToDetermine:
          return const Failure(LocationUnavailableFailure());
        case LocationPermission.whileInUse || LocationPermission.always:
          break;
      }
      if (!await _geolocator.isLocationServiceEnabled()) {
        return const Failure(LocationDisabledFailure());
      }
      final accuracy = await _geolocator.getLocationAccuracy();
      if (accuracy == LocationAccuracyStatus.reduced) {
        return const Failure(ApproximateLocationFailure());
      }
      return const Success(null);
    } on LocationServiceDisabledException {
      return const Failure(LocationDisabledFailure());
    } catch (_) {
      return const Failure(LocationUnavailableFailure());
    }
  }

  /// The platform may first deliver a position kept from an earlier request:
  /// its timestamp is checked, and an old one is asked again.
  @override
  Future<Result<GeoLocation>> getCurrentLocation() async {
    try {
      for (var attempt = 1; attempt <= _maxAttempts; attempt++) {
        final position = await _geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: timeLimit,
          ),
        );
        if (_clock().difference(position.timestamp) <= maxAge) {
          return Success(
            GeoLocation(
              latitude: position.latitude,
              longitude: position.longitude,
              // The platform reports 0 when it does not know the accuracy.
              accuracyMeters: position.accuracy > 0 ? position.accuracy : null,
            ),
          );
        }
        if (attempt < _maxAttempts) await Future<void>.delayed(retryDelay);
      }
      return const Failure(LocationUnavailableFailure());
    } on LocationServiceDisabledException {
      return const Failure(LocationDisabledFailure());
    } on PermissionDeniedException {
      return const Failure(LocationPermissionDeniedFailure());
    } catch (_) {
      // Includes the TimeoutException of [timeLimit].
      return const Failure(LocationUnavailableFailure());
    }
  }

  @override
  Future<void> openAppSettings() => _geolocator.openAppSettings();

  @override
  Future<void> openLocationSettings() => _geolocator.openLocationSettings();
}
