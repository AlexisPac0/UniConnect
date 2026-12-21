import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_check_in_result.dart';
import 'package:uniconnect/features/attendance/domain/usecases/check_in_attendance.dart';

part 'attendance_check_in_state.dart';

class AttendanceCheckInCubit extends Cubit<AttendanceCheckInState> {
  AttendanceCheckInCubit(this._checkIn)
    : super(const AttendanceCheckInScanning());

  final CheckInAttendance _checkIn;
  bool _isVerifying = false;

  Future<void> scan(String token) async {
    if (_isVerifying) return;
    final normalized = token.trim();
    if (normalized.isEmpty) return;

    _isVerifying = true;
    emit(const AttendanceCheckInVerifying());

    final permission = await Geolocator.checkPermission();
    final effectivePermission = permission == LocationPermission.denied
        ? await Geolocator.requestPermission()
        : permission;
    if (effectivePermission == LocationPermission.denied ||
        effectivePermission == LocationPermission.deniedForever) {
      _isVerifying = false;
      emit(
        const AttendanceCheckInError(
          PermissionFailure('Location permission is required to check in.'),
        ),
      );
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      final result = await _checkIn(
        CheckInAttendanceParams(
          token: normalized,
          latitude: position.latitude,
          longitude: position.longitude,
        ),
      );
      if (isClosed) return;
      switch (result) {
        case Success(value: final success):
          emit(AttendanceCheckInSuccessState(success));
        case Failure(:final failure):
          emit(AttendanceCheckInError(failure));
      }
    } catch (error) {
      if (!isClosed) {
        emit(
          AttendanceCheckInError(
            UnexpectedFailure(
              message: 'Could not determine your location.',
              cause: error,
            ),
          ),
        );
      }
    } finally {
      _isVerifying = false;
    }
  }

  void reset() => emit(const AttendanceCheckInScanning());
}
