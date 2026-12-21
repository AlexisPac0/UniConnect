import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/data/datasources/attendance_check_in_data_source.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_check_in_result.dart';
import 'package:uniconnect/features/attendance/domain/failures/attendance_failures.dart';
import 'package:uniconnect/features/attendance/domain/repositories/attendance_check_in_repository.dart';

class AttendanceCheckInRepositoryImpl implements AttendanceCheckInRepository {
  const AttendanceCheckInRepositoryImpl(this._dataSource);

  final AttendanceCheckInDataSource _dataSource;

  @override
  Future<Result<AttendanceCheckInResult>> checkIn({
    required String token,
    required double latitude,
    required double longitude,
  }) async {
    try {
      return Success(
        await _dataSource.checkIn(
          token: token,
          latitude: latitude,
          longitude: longitude,
        ),
      );
    } on FirebaseFunctionsException catch (error) {
      final details = error.details;
      final kind = details is Map ? details['kind'] : null;
      if (kind == 'expired') {
        return const Failure(ExpiredQrCodeFailure());
      }
      if (kind == 'closed') {
        return const Failure(ClosedAttendanceSessionFailure());
      }
      if (kind == 'wrong-course') {
        return const Failure(WrongCourseFailure());
      }
      if (kind == 'outside-area') {
        return const Failure(OutsideAttendanceAreaFailure());
      }
      return Failure(switch (error.code) {
        'expired-code' => const ExpiredQrCodeFailure(),
        'closed-session' => const ClosedAttendanceSessionFailure(),
        'wrong-course' || 'permission-denied' => const WrongCourseFailure(),
        'outside-area' => const OutsideAttendanceAreaFailure(),
        'invalid-argument' || 'not-found' => const InvalidQrCodeFailure(),
        'unavailable' || 'deadline-exceeded' => const NetworkFailure(),
        _ => UnexpectedFailure(message: 'Check-in failed', cause: error),
      });
    } catch (error) {
      return Failure(
        UnexpectedFailure(message: 'Check-in failed', cause: error),
      );
    }
  }
}
