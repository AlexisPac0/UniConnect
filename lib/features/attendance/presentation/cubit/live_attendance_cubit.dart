import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/session/app_session.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_entry.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/entities/live_attendance.dart';
import 'package:uniconnect/features/attendance/domain/usecases/correct_attendance.dart';
import 'package:uniconnect/features/attendance/domain/usecases/watch_live_attendance.dart';

part 'live_attendance_state.dart';

/// State of the live attendance screen of professors (SCRUM-42). Listens to
/// the attendance of one session until it is closed.
class LiveAttendanceCubit extends Cubit<LiveAttendanceState> {
  LiveAttendanceCubit({
    required WatchLiveAttendance watchLiveAttendance,
    required CorrectAttendance correctAttendance,
    required AppSession session,
    required AttendanceSession attendanceSession,
    this.offlineDelay = const Duration(seconds: 2),
  }) : _watchLiveAttendance = watchLiveAttendance,
       _correctAttendance = correctAttendance,
       _session = session,
       _attendanceSession = attendanceSession,
       super(const LiveAttendanceLoading());

  /// How long a list may stay unconfirmed before the connection is considered
  /// lost. The first list normally comes from the cache, just before the one
  /// of the server.
  final Duration offlineDelay;

  final WatchLiveAttendance _watchLiveAttendance;
  final CorrectAttendance _correctAttendance;
  final AppSession _session;
  final AttendanceSession _attendanceSession;

  StreamSubscription<Result<LiveAttendance>>? _subscription;
  Timer? _offlineTimer;
  LiveAttendance? _latest;

  /// Starts listening, or starts again after a failure.
  void watch() {
    _stop();
    _latest = null;
    emit(const LiveAttendanceLoading());
    _subscription = _watchLiveAttendance(_attendanceSession).listen((result) {
      switch (result) {
        case Success(value: final attendance):
          _onAttendance(attendance);
        case Failure(:final failure):
          _stop();
          emit(LiveAttendanceLoadFailure(failure));
      }
    });
  }

  void _onAttendance(LiveAttendance attendance) {
    _latest = attendance;
    if (attendance.isFromCache) {
      _offlineTimer ??= Timer(offlineDelay, () => _show(isOffline: true));
      // An empty cache does not mean that the course has no student.
      if (attendance.entries.isEmpty && state is LiveAttendanceLoading) return;
      _show();
    } else {
      _offlineTimer?.cancel();
      _offlineTimer = null;
      _show(isOffline: false);
    }
  }

  void _show({bool? isOffline}) {
    final attendance = _latest;
    if (isClosed || attendance == null) return;
    emit(switch (state) {
      final LiveAttendanceLoaded loaded => loaded.copyWith(
        attendance: attendance,
        isOffline: isOffline,
      ),
      _ => LiveAttendanceLoaded(
        attendance: attendance,
        isOffline: isOffline ?? false,
      ),
    });
  }

  /// Marks the student of [entry] present or absent. The list keeps showing
  /// what is recorded: it changes when the backend confirms the correction.
  Future<void> correct(AttendanceEntry entry, {required bool isPresent}) async {
    final current = state;
    final studentId = entry.studentId;
    if (current is! LiveAttendanceLoaded ||
        current.savingStudentIds.contains(studentId)) {
      return;
    }
    final professorId = switch (_session.state) {
      SessionSignedIn(:final userId) => userId,
      _ => null,
    };
    if (professorId == null) {
      emit(current.copyWith(failure: const SignedOutFailure()));
      return;
    }

    emit(
      current.copyWith(
        savingStudentIds: {...current.savingStudentIds, studentId},
      ),
    );
    final result = await _correctAttendance(
      CorrectAttendanceParams(
        session: _attendanceSession,
        entry: entry,
        isPresent: isPresent,
        professorId: professorId,
      ),
    );
    final latest = state;
    if (isClosed || latest is! LiveAttendanceLoaded) return;
    emit(
      latest.copyWith(
        savingStudentIds: {...latest.savingStudentIds}..remove(studentId),
        failure: switch (result) {
          Success() => null,
          Failure(:final failure) => failure,
        },
      ),
    );
  }

  void _stop() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _offlineTimer?.cancel();
    _offlineTimer = null;
  }

  @override
  Future<void> close() {
    _stop();
    return super.close();
  }
}
