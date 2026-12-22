import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/attendance/domain/entities/geo_location.dart';
import 'package:uniconnect/features/attendance/domain/entities/geofence.dart';
import 'package:uniconnect/features/attendance/domain/failures/check_in_location_failures.dart';
import 'package:uniconnect/features/attendance/domain/repositories/location_repository.dart';

/// Checks that the student is in the given area (UC11, SCRUM-40).
///
/// Returns the verified position. The boundary of the area is inside.
class VerifyCheckInLocation extends UseCase<GeoLocation, Geofence> {
  const VerifyCheckInLocation(this._repository);

  final LocationRepository _repository;

  @override
  Future<Result<GeoLocation>> call(Geofence params) async {
    final result = await _repository.getCurrentLocation();
    return switch (result) {
      Failure() => result,
      Success(value: final location) => _verify(location, params),
    };
  }

  Result<GeoLocation> _verify(GeoLocation location, Geofence area) {
    if (!location.isValid) return const Failure(LocationUnavailableFailure());

    final accuracy = location.accuracyMeters;
    if (accuracy == null || accuracy > area.radiusMeters) {
      return Failure(
        InaccurateLocationFailure(
          accuracyMeters: accuracy,
          radiusMeters: area.radiusMeters,
        ),
      );
    }
    if (!area.contains(location)) {
      return Failure(
        OutsideFacultyAreaFailure(
          distanceMeters: area.distanceFrom(location),
          radiusMeters: area.radiusMeters,
        ),
      );
    }
    return Success(location);
  }
}
