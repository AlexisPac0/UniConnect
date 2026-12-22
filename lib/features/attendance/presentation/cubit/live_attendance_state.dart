part of 'live_attendance_cubit.dart';

sealed class LiveAttendanceState extends Equatable {
  const LiveAttendanceState();

  @override
  List<Object?> get props => [];
}

/// Waiting for the first list.
final class LiveAttendanceLoading extends LiveAttendanceState {
  const LiveAttendanceLoading();
}

/// The list could not be loaded, or its updates have stopped.
final class LiveAttendanceLoadFailure extends LiveAttendanceState {
  const LiveAttendanceLoadFailure(this.failure);

  final AppFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The list as last received.
final class LiveAttendanceLoaded extends LiveAttendanceState {
  const LiveAttendanceLoaded({
    required this.attendance,
    this.isOffline = false,
    this.savingStudentIds = const {},
    this.failure,
  });

  final LiveAttendance attendance;

  /// Whether the connection is lost: the list may be out of date.
  final bool isOffline;

  /// Students whose correction is being saved.
  final Set<String> savingStudentIds;

  /// Why the last correction could not be saved.
  final AppFailure? failure;

  /// [failure] replaces the previous one.
  LiveAttendanceLoaded copyWith({
    LiveAttendance? attendance,
    bool? isOffline,
    Set<String>? savingStudentIds,
    AppFailure? failure,
  }) {
    return LiveAttendanceLoaded(
      attendance: attendance ?? this.attendance,
      isOffline: isOffline ?? this.isOffline,
      savingStudentIds: savingStudentIds ?? this.savingStudentIds,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [attendance, isOffline, savingStudentIds, failure];
}
