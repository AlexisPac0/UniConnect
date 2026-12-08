part of 'timetable_cubit.dart';

/// Length of the period shown by the timetable.
enum TimetableMode { day, week }

/// Lectures of one calendar day, for the week view.
typedef TimetableDay = ({DateTime day, List<Lecture> lectures});

/// Every state knows the period shown, so the day/week selector and the
/// date navigation stay visible while loading or after an error.
sealed class TimetableState extends Equatable {
  const TimetableState({
    required this.mode,
    required this.date,
    required this.today,
  });

  final TimetableMode mode;

  /// Midnight of the selected day. In the week view, any day of the week
  /// shown; going back to the day view shows that day.
  final DateTime date;

  /// Midnight of the current day, to highlight it.
  final DateTime today;

  /// The period shown: the day or the week of [date].
  DateRange get range => rangeOf(mode, date);

  static DateRange rangeOf(TimetableMode mode, DateTime date) {
    return switch (mode) {
      TimetableMode.day => DateRange.day(date),
      TimetableMode.week => DateRange.week(date),
    };
  }

  @override
  List<Object?> get props => [mode, date, today];
}

final class TimetableLoading extends TimetableState {
  const TimetableLoading({
    required super.mode,
    required super.date,
    required super.today,
  });
}

/// The lectures could not be loaded because of [failure]; the screen
/// translates it and offers to retry.
final class TimetableLoadError extends TimetableState {
  const TimetableLoadError({
    required super.mode,
    required super.date,
    required super.today,
    required this.failure,
  });

  final AppFailure failure;

  @override
  List<Object?> get props => [...super.props, failure];
}

/// The lectures of the period, sorted by start time. Empty when the student
/// has no lecture in the period.
final class TimetableLoaded extends TimetableState {
  const TimetableLoaded({
    required super.mode,
    required super.date,
    required super.today,
    required this.lectures,
  });

  final List<Lecture> lectures;

  /// The [lectures] grouped by the day they start, in order. Days without
  /// lectures are left out.
  List<TimetableDay> get days {
    final days = <TimetableDay>[];
    for (final lecture in lectures) {
      final start = lecture.startTime;
      final day = DateTime(start.year, start.month, start.day);
      if (days.isEmpty || days.last.day != day) {
        days.add((day: day, lectures: [lecture]));
      } else {
        days.last.lectures.add(lecture);
      }
    }
    return days;
  }

  @override
  List<Object?> get props => [...super.props, lectures];
}
