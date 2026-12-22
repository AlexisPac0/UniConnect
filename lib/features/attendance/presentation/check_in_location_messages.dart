import 'package:intl/intl.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/features/attendance/domain/failures/check_in_location_failures.dart';

/// Localized messages of the location step of a check-in (SCRUM-40).
extension CheckInLocationMessages on AppLocalizations {
  String checkInLocationMessage(AppFailure failure) {
    if (failure is! CheckInLocationFailure) {
      return failureMessage(
        failure,
        unexpected: checkInLocationErrorUnavailable,
      );
    }
    return switch (failure) {
      LocationPermissionDeniedFailure() => checkInLocationErrorDenied,
      LocationPermissionBlockedFailure() => checkInLocationErrorBlocked,
      ApproximateLocationFailure() => checkInLocationErrorApproximate,
      LocationDisabledFailure() => checkInLocationErrorDisabled,
      LocationUnavailableFailure() => checkInLocationErrorUnavailable,
      InaccurateLocationFailure(:final accuracyMeters?, :final radiusMeters) =>
        checkInLocationErrorInaccurate(
          _distance(accuracyMeters),
          _distance(radiusMeters),
        ),
      InaccurateLocationFailure() => checkInLocationErrorAccuracyUnknown,
      OutsideFacultyAreaFailure(:final distanceMeters, :final radiusMeters) =>
        checkInLocationErrorOutside(
          _distance(distanceMeters),
          _distance(radiusMeters),
        ),
    };
  }

  /// Rounded up, so that a student just outside a 250 m radius reads 251 m.
  String _distance(double meters) {
    final rounded = meters.ceil();
    return rounded < 1000
        ? '$rounded m'
        : '${NumberFormat('#,##0.0', localeName).format(rounded / 1000)} km';
  }
}
