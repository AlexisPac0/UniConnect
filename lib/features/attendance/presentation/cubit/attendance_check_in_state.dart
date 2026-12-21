part of 'attendance_check_in_cubit.dart';

sealed class AttendanceCheckInState extends Equatable {
  const AttendanceCheckInState();

  @override
  List<Object?> get props => [];
}

final class AttendanceCheckInScanning extends AttendanceCheckInState {
  const AttendanceCheckInScanning();
}

final class AttendanceCheckInVerifying extends AttendanceCheckInState {
  const AttendanceCheckInVerifying();
}

final class AttendanceCheckInSuccessState extends AttendanceCheckInState {
  const AttendanceCheckInSuccessState(this.result);

  final AttendanceCheckInResult result;

  @override
  List<Object?> get props => [result];
}

final class AttendanceCheckInError extends AttendanceCheckInState {
  const AttendanceCheckInError(this.failure);

  final AppFailure failure;

  @override
  List<Object?> get props => [failure];
}
