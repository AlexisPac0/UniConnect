import 'package:equatable/equatable.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_check_in_result.dart';
import 'package:uniconnect/features/attendance/domain/repositories/attendance_check_in_repository.dart';

class CheckInAttendanceParams extends Equatable {
  const CheckInAttendanceParams({
    required this.token,
    required this.latitude,
    required this.longitude,
  });

  final String token;
  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [token, latitude, longitude];
}

class CheckInAttendance
    extends UseCase<AttendanceCheckInResult, CheckInAttendanceParams> {
  const CheckInAttendance(this._repository);

  final AttendanceCheckInRepository _repository;

  @override
  Future<Result<AttendanceCheckInResult>> call(CheckInAttendanceParams params) {
    return _repository.checkIn(
      token: params.token,
      latitude: params.latitude,
      longitude: params.longitude,
    );
  }
}
