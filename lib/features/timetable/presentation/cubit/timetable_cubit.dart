import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/network/connectivity_monitor.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/session/user_role.dart';
import 'package:uniconnect/features/timetable/domain/entities/date_range.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/entities/student_timetable.dart';
import 'package:uniconnect/features/timetable/domain/usecases/cancel_lecture.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_professor_lectures.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_student_timetable.dart';
import 'package:uniconnect/features/timetable/domain/usecases/move_lecture.dart';

part 'timetable_state.dart';

/// State and actions for a student or professor timetable.
///
/// The selected day/week is retained while loading and after errors. Older
/// overlapping requests are ignored so a late response cannot replace the
/// period the user most recently selected.
///
/// A student's timetable shown without network is refreshed when the network
/// comes back.
class TimetableCubit extends Cubit<TimetableState> {
  TimetableCubit({
    required GetStudentTimetable getStudentTimetable,
    required GetProfessorLectures getProfessorLectures,
    required MoveLecture moveLecture,
    required CancelLecture cancelLecture,
    required ConnectivityMonitor connectivity,
    required String userId,
    required UserRole role,
    DateTime Function() now = DateTime.now,
  }) : _getStudentTimetable = getStudentTimetable,
       _getProfessorLectures = getProfessorLectures,
       _moveLecture = moveLecture,
       _cancelLecture = cancelLecture,
       _userId = userId,
       _role = role,
       _now = now,
       super(
         TimetableLoading(
           mode: TimetableMode.day,
           date: _dayOf(now()),
           today: _dayOf(now()),
         ),
       ) {
    if (_role != UserRole.professor) {
      _reconnections = connectivity.onReconnected.listen(
        (_) => _onReconnected(),
      );
    }
  }

  final GetStudentTimetable _getStudentTimetable;
  final GetProfessorLectures _getProfessorLectures;
  final MoveLecture _moveLecture;
  final CancelLecture _cancelLecture;
  final String _userId;
  final UserRole _role;
  final DateTime Function() _now;

  StreamSubscription<void>? _reconnections;

  int _lastRequest = 0;

  Future<void> load() => _load(state.mode, state.date);

  Future<void> refresh() => _load(state.mode, state.date, showLoading: false);

  Future<void> setMode(TimetableMode mode) async {
    if (mode == state.mode) return;
    await _load(mode, state.date);
  }

  Future<void> previous() => _load(state.mode, _shift(-1));

  Future<void> next() => _load(state.mode, _shift(1));

  Future<void> goToToday() => _load(state.mode, _dayOf(_now()));

  Future<bool> move({
    required Lecture lecture,
    required String room,
    required DateTime startTime,
    required DateTime endTime,
  }) {
    return _updateLecture(
      lecture,
      () => _moveLecture(
        MoveLectureParams(
          lecture: lecture,
          room: room,
          startTime: startTime,
          endTime: endTime,
        ),
      ),
    );
  }

  Future<bool> cancel({required Lecture lecture, String? reason}) {
    return _updateLecture(
      lecture,
      () =>
          _cancelLecture(CancelLectureParams(lecture: lecture, reason: reason)),
    );
  }

  Future<bool> _updateLecture(
    Lecture lecture,
    Future<Result<Lecture>> Function() update,
  ) async {
    final current = state;
    if (_role != UserRole.professor || current is! TimetableLoaded) {
      return false;
    }

    emit(current.withUpdating(lecture.id));
    final result = await update();
    if (isClosed) return false;

    switch (result) {
      case Success():
        await refresh();
        return true;
      case Failure(:final failure):
        if (state case final TimetableLoaded loaded) {
          emit(loaded.withActionFailure(failure));
        }
        return false;
    }
  }

  @override
  Future<void> close() async {
    await _reconnections?.cancel();
    return super.close();
  }

  Future<void> _onReconnected() async {
    final isOffline = switch (state) {
      TimetableLoaded(:final isOffline) => isOffline,
      TimetableLoadError(:final failure) => failure is NetworkFailure,
      TimetableLoading() => false,
    };
    if (isOffline) await refresh();
  }

  DateTime _shift(int steps) {
    final days = state.mode == TimetableMode.day
        ? steps
        : steps * DateTime.daysPerWeek;
    final date = state.date;
    return DateTime(date.year, date.month, date.day + days);
  }

  Future<void> _load(
    TimetableMode mode,
    DateTime date, {
    bool showLoading = true,
  }) async {
    final request = ++_lastRequest;
    final today = _dayOf(_now());
    final range = TimetableState.rangeOf(mode, date);
    if (showLoading) {
      emit(TimetableLoading(mode: mode, date: date, today: today));
    }

    final Result<StudentTimetable> result;
    if (_role == UserRole.professor) {
      result = switch (await _getProfessorLectures(_userId)) {
        Success(:final value) => Success(
          StudentTimetable(lectures: value, isOffline: false),
        ),
        Failure(:final failure) => Failure(failure),
      };
    } else {
      result = await _getStudentTimetable(
        StudentTimetableParams(studentId: _userId, range: range),
      );
    }
    if (isClosed || request != _lastRequest) return;

    emit(switch (result) {
      Success(:final value) => TimetableLoaded(
        mode: mode,
        date: date,
        today: today,
        lectures: [
          for (final lecture in value.lectures)
            if (range.contains(lecture.startTime)) lecture,
        ],
        isOffline: value.isOffline,
        lastSyncedAt: value.lastSyncedAt,
      ),
      Failure(:final failure) => TimetableLoadError(
        mode: mode,
        date: date,
        today: today,
        failure: failure,
      ),
    });
  }

  static DateTime _dayOf(DateTime moment) {
    return DateTime(moment.year, moment.month, moment.day);
  }
}
