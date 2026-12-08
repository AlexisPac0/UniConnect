import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timetable_grid_view/src/grid_placement.dart';
import 'package:timetable_view_core/timetable_view_core.dart';

/// The lectures on an hourly grid: one column for a day; Monday to Friday
/// for a week, plus Saturday and Sunday when the weekend has lectures.
///
/// Overlapping lectures are side by side, moved and cancelled ones have
/// their own colour and icon, and tapping a lecture opens its details.
class GridTimetableLayout implements TimetableLayout {
  const GridTimetableLayout({
    this.hourHeight = 64,
    this.firstHour = 8,
    this.lastHour = 18,
  });

  /// Height of one hour of the grid, in logical pixels.
  final double hourHeight;

  /// First hour always shown; earlier lectures extend the grid.
  final int firstHour;

  /// Hour at which the grid ends at the earliest; later lectures extend it.
  final int lastHour;

  @override
  String get id => 'grid';

  @override
  IconData get icon => Icons.calendar_view_week_outlined;

  @override
  TimetableLayoutLabel get label =>
      const TimetableLayoutLabel(en: 'Grid', hr: 'Mreža');

  @override
  Widget build(
    BuildContext context,
    TimetableLayoutData data,
    TimetableLayoutDelegate delegate,
  ) {
    return _TimetableGrid(layout: this, data: data, delegate: delegate);
  }

  /// The days shown as columns.
  List<DateTime> columnsOf(TimetableLayoutData data) {
    if (data.period == TimetablePeriod.day) return [data.start];
    final hasWeekend = data.entries.any(
      (entry) => entry.start.weekday >= DateTime.saturday,
    );
    return [
      for (final day in data.daysInPeriod)
        if (hasWeekend || day.weekday <= DateTime.friday) day,
    ];
  }

  /// The first and the last hour of the grid: [firstHour] to [lastHour],
  /// extended to show every entry.
  (int, int) hoursOf(TimetableLayoutData data) {
    var first = firstHour;
    var last = lastHour;
    for (final entry in data.entries) {
      first = math.min(first, entry.start.hour);
      last = math.max(last, _endHour(entry));
    }
    return (first, math.min(last, Duration.hoursPerDay));
  }

  static int _endHour(TimetableEntry entry) {
    final start = entry.start;
    final nextMidnight = DateTime(start.year, start.month, start.day + 1);
    if (!entry.end.isBefore(nextMidnight)) return Duration.hoursPerDay;
    final end = entry.end;
    final partial = end.minute > 0 || end.second > 0;
    return end.hour + (partial ? 1 : 0);
  }
}

/// Narrowest width of the hour axis; it grows to fit its widest label.
const double _minAxisWidth = 52;
const double _minTileHeight = 24;
const double _wideTile = 120;

class _TimetableGrid extends StatelessWidget {
  const _TimetableGrid({
    required this.layout,
    required this.data,
    required this.delegate,
  });

  final GridTimetableLayout layout;
  final TimetableLayoutData data;
  final TimetableLayoutDelegate delegate;

  @override
  Widget build(BuildContext context) {
    final columns = layout.columnsOf(data);
    final (firstHour, lastHour) = layout.hoursOf(data);
    final banner = delegate.buildBanner(context);
    final hours = lastHour - firstHour;
    final axis = _HourAxis.of(context, firstHour: firstHour, hours: hours);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (banner != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              TimetableSpacing.md,
              TimetableSpacing.sm,
              TimetableSpacing.md,
              0,
            ),
            child: banner,
          ),
        if (data.period == TimetablePeriod.week)
          _DayHeaders(
            days: columns,
            data: data,
            delegate: delegate,
            axisWidth: axis.width,
          ),
        Expanded(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: TimetableSpacing.md),
            child: SizedBox(
              height: hours * layout.hourHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: axis.width,
                    child: _HourAxisLabels(
                      axis: axis,
                      hourHeight: layout.hourHeight,
                    ),
                  ),
                  for (final day in columns)
                    Expanded(
                      child: _DayColumn(
                        day: day,
                        isToday: data.isToday(day),
                        placements: placeEntries(data.entriesOn(day)),
                        firstHour: firstHour,
                        hours: hours,
                        hourHeight: layout.hourHeight,
                        delegate: delegate,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Short weekday and day of the month above each column of a week.
class _DayHeaders extends StatelessWidget {
  const _DayHeaders({
    required this.days,
    required this.data,
    required this.delegate,
    required this.axisWidth,
  });

  final List<DateTime> days;
  final TimetableLayoutData data;
  final TimetableLayoutDelegate delegate;

  /// Width of the hour axis, left empty above it.
  final double axisWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final weekday = DateFormat.localeExists(locale)
        ? DateFormat.E(locale)
        : DateFormat.E();

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: TimetableSpacing.xs),
        child: Row(
          children: [
            SizedBox(width: axisWidth),
            for (final day in days)
              Expanded(
                child: Semantics(
                  header: true,
                  label: delegate.dayLabel(context, day),
                  excludeSemantics: true,
                  child: _DayHeader(
                    weekday: weekday.format(day),
                    day: day.day,
                    isToday: data.isToday(day),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.weekday,
    required this.day,
    required this.isToday,
  });

  final String weekday;
  final int day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = isToday ? colors.primary : colors.onSurfaceVariant;
    return Column(
      children: [
        Text(
          weekday,
          style: theme.textTheme.labelSmall?.copyWith(color: color),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          '$day',
          style: theme.textTheme.titleSmall?.copyWith(
            color: color,
            fontWeight: isToday ? FontWeight.bold : null,
          ),
        ),
      ],
    );
  }
}

/// The hours on the left of the grid, in the 12/24-hour format of the
/// device, and the width that fits the widest one ("10:00 AM" in English).
class _HourAxis {
  const _HourAxis({
    required this.labels,
    required this.style,
    required this.width,
  });

  factory _HourAxis.of(
    BuildContext context, {
    required int firstHour,
    required int hours,
  }) {
    final theme = Theme.of(context);
    final localizations = MaterialLocalizations.of(context);
    final use24Hour = MediaQuery.alwaysUse24HourFormatOf(context);
    final style = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final labels = [
      for (var i = 0; i < hours; i++)
        localizations.formatTimeOfDay(
          TimeOfDay(hour: firstHour + i, minute: 0),
          alwaysUse24HourFormat: use24Hour,
        ),
    ];

    var widest = 0.0;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }

    return _HourAxis(
      labels: labels,
      style: style,
      width: math.max(
        _minAxisWidth,
        (widest + 2 * TimetableSpacing.xs).ceilToDouble(),
      ),
    );
  }

  /// One label per hour, from the first hour of the grid.
  final List<String> labels;
  final TextStyle? style;
  final double width;
}

class _HourAxisLabels extends StatelessWidget {
  const _HourAxisLabels({required this.axis, required this.hourHeight});

  final _HourAxis axis;
  final double hourHeight;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Stack(
        children: [
          for (final (i, label) in axis.labels.indexed)
            Positioned(
              top: i * hourHeight,
              left: 0,
              right: TimetableSpacing.xs,
              child: Text(
                label,
                style: axis.style,
                textAlign: TextAlign.end,
                maxLines: 1,
              ),
            ),
        ],
      ),
    );
  }
}

class _DayColumn extends StatelessWidget {
  const _DayColumn({
    required this.day,
    required this.isToday,
    required this.placements,
    required this.firstHour,
    required this.hours,
    required this.hourHeight,
    required this.delegate,
  });

  final DateTime day;
  final bool isToday;
  final List<GridPlacement> placements;
  final int firstHour;
  final int hours;
  final double hourHeight;
  final TimetableLayoutDelegate delegate;

  /// Position of [moment] from the top of the grid, on the wall clock so
  /// that it matches the hour axis on daylight saving days.
  double _offsetOf(DateTime moment) {
    final nextMidnight = DateTime(day.year, day.month, day.day + 1);
    final minutes = moment.isBefore(nextMidnight)
        ? moment.hour * 60 + moment.minute
        : Duration.minutesPerDay;
    return (minutes - firstHour * 60) / 60 * hourHeight;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isToday ? colors.surfaceContainerLow : null,
        border: Border(left: BorderSide(color: colors.outlineVariant)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return Stack(
            children: [
              for (var i = 1; i < hours; i++)
                Positioned(
                  top: i * hourHeight,
                  left: 0,
                  right: 0,
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: colors.outlineVariant,
                  ),
                ),
              for (final placement in placements) _positioned(placement, width),
            ],
          );
        },
      ),
    );
  }

  Widget _positioned(GridPlacement placement, double width) {
    final entry = placement.entry;
    final top = _offsetOf(entry.start);
    final height = math.max(_offsetOf(entry.end) - top, _minTileHeight);
    final laneWidth = width / placement.lanes;
    return Positioned(
      key: ValueKey('grid-entry-${entry.id}'),
      top: top,
      height: height,
      left: placement.lane * laneWidth + TimetableSpacing.xxs,
      width: laneWidth - 2 * TimetableSpacing.xxs,
      child: _EntryTile(
        entry: entry,
        delegate: delegate,
        wide: laneWidth >= _wideTile,
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.delegate,
    required this.wide,
  });

  final TimetableEntry entry;
  final TimetableLayoutDelegate delegate;

  /// Whether there is room for the name of the course.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (background, foreground, icon) = switch (entry.status) {
      TimetableEntryStatus.scheduled => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
        null,
      ),
      TimetableEntryStatus.moved => (
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
        Icons.update,
      ),
      TimetableEntryStatus.cancelled => (
        colors.errorContainer,
        colors.onErrorContainer,
        Icons.event_busy_outlined,
      ),
    };
    final titleStyle = theme.textTheme.labelMedium?.copyWith(
      color: foreground,
      fontWeight: FontWeight.bold,
      decoration: entry.isCancelled ? TextDecoration.lineThrough : null,
    );
    final detailStyle = theme.textTheme.labelSmall?.copyWith(color: foreground);
    final time = delegate.timeRangeLabel(context, entry.start, entry.end);
    final status = entry.status == TimetableEntryStatus.scheduled
        ? null
        : delegate.statusLabel(context, entry.status);

    return Semantics(
      button: true,
      label: [entry.courseName, time, entry.room, ?status].join(', '),
      excludeSemantics: true,
      child: Material(
        color: background,
        borderRadius: TimetableRadius.smAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => delegate.openEntry(context, entry),
          child: Padding(
            padding: const EdgeInsets.all(TimetableSpacing.xs),
            child: ClipRect(
              // Short lectures show what fits, without overflow errors.
              child: OverflowBox(
                alignment: AlignmentDirectional.topStart,
                maxHeight: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        if (icon != null) ...[
                          Icon(
                            icon,
                            size: titleStyle?.fontSize,
                            color: foreground,
                          ),
                          const SizedBox(width: TimetableSpacing.xxs),
                        ],
                        Flexible(
                          child: Text(
                            entry.courseCode,
                            style: titleStyle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      entry.room,
                      style: detailStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (wide)
                      Text(
                        entry.courseName,
                        style: detailStyle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    Text(
                      time,
                      style: detailStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
