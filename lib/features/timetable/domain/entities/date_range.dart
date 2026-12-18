import 'package:equatable/equatable.dart';

/// A period of time from [start] (included) to [end] (excluded), e.g. the day
/// or the week shown by the timetable.
///
/// With an excluded end, consecutive periods never overlap: the week
/// `[Monday 00:00, next Monday 00:00)` holds a lecture at Sunday 23:00 but not
/// one at next Monday 00:00.
///
/// Days are computed with calendar arithmetic (`DateTime(y, m, d + 1)`), not
/// by adding 24 hours, so that a period stays aligned on midnight across
/// daylight saving time changes.
class DateRange extends Equatable {
  /// Throws an [ArgumentError] unless [end] is after [start].
  DateRange(this.start, this.end) {
    if (!end.isAfter(start)) {
      throw ArgumentError.value(end, 'end', 'must be after start ($start)');
    }
  }

  /// The calendar day of [date], from its midnight to the next one.
  factory DateRange.day(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    return DateRange(start, DateTime(start.year, start.month, start.day + 1));
  }

  /// The week of [date], from Monday 00:00 to the next Monday 00:00
  /// (ISO 8601 weeks, as used by Croatian universities).
  factory DateRange.week(DateTime date) {
    final monday = DateTime(
      date.year,
      date.month,
      date.day - (date.weekday - DateTime.monday),
    );
    return DateRange(
      monday,
      DateTime(monday.year, monday.month, monday.day + DateTime.daysPerWeek),
    );
  }

  /// First instant of the period, included.
  final DateTime start;

  /// First instant after the period, excluded.
  final DateTime end;

  /// Midnight of each calendar day of the period, in order.
  List<DateTime> get days => [
    for (
      var day = DateTime(start.year, start.month, start.day);
      day.isBefore(end);
      day = DateTime(day.year, day.month, day.day + 1)
    )
      day,
  ];

  /// Whether [moment] is in `[start, end)`.
  bool contains(DateTime moment) {
    return !moment.isBefore(start) && moment.isBefore(end);
  }

  @override
  List<Object?> get props => [start, end];

  @override
  String toString() => 'DateRange($start, $end)';
}
