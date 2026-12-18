import 'package:flutter/material.dart';
import 'package:uniconnect/core/l10n/l10n.dart';

/// Dates and times of the timetable, in the format of the app language
/// ([MaterialLocalizations]) and the 12/24-hour setting of the device.
extension LectureFormatting on BuildContext {
  MaterialLocalizations get _localizations => MaterialLocalizations.of(this);

  /// `9:00 AM – 10:30 AM`, or `09:00 – 10:30` on a 24-hour device.
  String timeRange(DateTime start, DateTime end) {
    return '${_time(start)} – ${_time(end)}';
  }

  /// `Wed, Dec 2`, prefixed with `Today · ` when [date] is [today].
  String dayLabel(DateTime date, {required DateTime today}) {
    final label = _localizations.formatMediumDate(date);
    return DateUtils.isSameDay(date, today)
        ? l10n.timetableTodayLabel(label)
        : label;
  }

  /// `Wednesday, December 2, 2026`.
  String fullDate(DateTime date) => _localizations.formatFullDate(date);

  /// `Wed, Dec 2, 8:00 AM`.
  String dateAndTime(DateTime moment) {
    return '${_localizations.formatMediumDate(moment)}, ${_time(moment)}';
  }

  /// `Nov 30 – Dec 6`: from the first to the last day of the period starting
  /// at [start] and ending, excluded, at [end].
  String periodLabel(DateTime start, DateTime end) {
    final lastDay = DateTime(end.year, end.month, end.day - 1);
    return '${_localizations.formatShortMonthDay(start)} – '
        '${_localizations.formatShortMonthDay(lastDay)}';
  }

  String _time(DateTime moment) {
    return _localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(moment),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(this),
    );
  }
}
