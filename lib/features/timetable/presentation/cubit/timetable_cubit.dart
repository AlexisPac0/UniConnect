import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/timetable/domain/entities/date_range.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_student_timetable.dart';

part 'timetable_state.dart';

/// State of the student timetable screen (UC5): which period is shown (a day
/// or a week around a date) and its lectures.
///
/// Starts on the day view of today. Every change of period reloads the
/// lectures; when the user moves faster than the network, only the result of
/// the last request is shown.
class TimetableCubit extends Cubit<TimetableState> {
  TimetableCubit({
    required GetStudentTimetable getStudentTimetable,
    required String studentId,
    DateTime Function() now = DateTime.now,
  }) : _getStudentTimetable = getStudentTimetable,
       _studentId = studentId,
       _now = now,
       super(
         TimetableLoading(
           mode: TimetableMode.day,
           date: _dayOf(now()),
           today: _dayOf(now()),
         ),
       );

  final GetStudentTimetable _getStudentTimetable;
  final String _studentId;
  final DateTime Function() _now;

  /// Incremented by each request, to drop the results of older ones.
  int _lastRequest = 0;

  /// Loads the period shown, e.g. on start or to retry after an error.
  Future<void> load() => _load(state.mode, state.date);

  /// Reloads the period shown while keeping it on screen (pull to refresh).
  Future<void> refresh() => _load(state.mode, state.date, showLoading: false);

  /// Switches between the day and the week of the selected date.
  Future<void> setMode(TimetableMode mode) async {
    if (mode == state.mode) return;
    await _load(mode, state.date);
  }

  /// The previous day or week.
  Future<void> previous() => _load(state.mode, _shift(-1));

  /// The next day or week.
  Future<void> next() => _load(state.mode, _shift(1));

  /// Today, or the current week.
  Future<void> goToToday() => _load(state.mode, _dayOf(_now()));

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
    if (showLoading) {
      emit(TimetableLoading(mode: mode, date: date, today: today));
    }
    final result = await _getStudentTimetable(
      StudentTimetableParams(
        studentId: _studentId,
        range: TimetableState.rangeOf(mode, date),
      ),
    );
    if (isClosed || request != _lastRequest) return;
    emit(switch (result) {
      Success(:final value) => TimetableLoaded(
        mode: mode,
        date: date,
        today: today,
        lectures: value,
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
