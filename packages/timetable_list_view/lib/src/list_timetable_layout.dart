import 'package:flutter/material.dart';
import 'package:timetable_view_core/timetable_view_core.dart';

/// The lectures as a list of the cards given by the app: those of the day,
/// or those of the week under a heading for each day.
class ListTimetableLayout implements TimetableLayout {
  const ListTimetableLayout();

  @override
  String get id => 'list';

  @override
  IconData get icon => Icons.view_agenda_outlined;

  @override
  TimetableLayoutLabel get label =>
      const TimetableLayoutLabel(en: 'List', hr: 'Popis');

  @override
  Widget build(
    BuildContext context,
    TimetableLayoutData data,
    TimetableLayoutDelegate delegate,
  ) {
    final banner = delegate.buildBanner(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(TimetableSpacing.md),
      children: [
        ?banner,
        if (data.period == TimetablePeriod.day)
          for (final entry in data.entries) delegate.buildEntry(context, entry)
        else
          for (final (:day, :entries) in data.days) ...[
            _DayHeader(label: delegate.dayLabel(context, day)),
            for (final entry in entries) delegate.buildEntry(context, entry),
          ],
      ],
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        TimetableSpacing.xs,
        TimetableSpacing.md,
        TimetableSpacing.xs,
        TimetableSpacing.xs,
      ),
      child: Semantics(
        header: true,
        child: Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
