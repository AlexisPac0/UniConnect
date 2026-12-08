import 'package:flutter/foundation.dart';
import 'package:timetable_view_core/src/timetable_entry.dart';

/// Length of the period shown by the timetable.
enum TimetablePeriod { day, week }

/// The entries of one day, for views that group them by day.
typedef TimetableDayEntries = ({DateTime day, List<TimetableEntry> entries});

/// What a [TimetableLayout] draws: the [entries] of one day or one week.
@immutable
class TimetableLayoutData {
  /// [entries] are sorted by start time; [start] and [end] are midnights,
  /// [end] excluded (a week starts on Monday).
  TimetableLayoutData({
    required this.period,
    required this.start,
    required this.end,
    required this.today,
    required List<TimetableEntry> entries,
  }) : entries = List.unmodifiable(
         <TimetableEntry>[...entries]
           ..sort((a, b) => a.start.compareTo(b.start)),
       );

  final TimetablePeriod period;

  /// First day of the period, at midnight.
  final DateTime start;

  /// Midnight after the last day of the period (excluded).
  final DateTime end;

  /// Midnight of the current day, to highlight it.
  final DateTime today;

  /// The entries of the period, by start time.
  final List<TimetableEntry> entries;

  /// Every day of the period, from [start] to [end] excluded.
  ///
  /// Uses calendar arithmetic so that days stay on midnight across daylight
  /// saving time changes.
  List<DateTime> get daysInPeriod {
    return [
      for (
        var day = start;
        day.isBefore(end);
        day = DateTime(day.year, day.month, day.day + 1)
      )
        day,
    ];
  }

  /// The days that have entries, in order, each with its entries.
  List<TimetableDayEntries> get days {
    final days = <TimetableDayEntries>[];
    for (final entry in entries) {
      final day = entry.day;
      if (days.isEmpty || days.last.day != day) {
        days.add((day: day, entries: [entry]));
      } else {
        days.last.entries.add(entry);
      }
    }
    return days;
  }

  /// The entries starting on [day].
  List<TimetableEntry> entriesOn(DateTime day) {
    final midnight = DateTime(day.year, day.month, day.day);
    return [
      for (final entry in entries)
        if (entry.day == midnight) entry,
    ];
  }

  bool isToday(DateTime day) {
    return day.year == today.year &&
        day.month == today.month &&
        day.day == today.day;
  }
}
