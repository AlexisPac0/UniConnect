import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_check_in_result.dart';

abstract interface class AttendanceCheckInRepository {
  Future<Result<AttendanceCheckInResult>> checkIn({
    required String token,
    required double latitude,
    required double longitude,
  });
}
