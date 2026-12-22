import 'package:flutter/material.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_entry.dart';

/// A student of the live attendance list: status, check-in time, whether the
/// entry was corrected by hand, and the present / absent choice.
class AttendanceEntryCard extends StatelessWidget {
  const AttendanceEntryCard({
    super.key,
    required this.entry,
    required this.onCorrect,
    this.isSaving = false,
  });

  final AttendanceEntry entry;

  /// Called with `true` for present, `false` for absent.
  final ValueChanged<bool> onCorrect;

  /// Whether a correction is being saved: the choice is disabled.
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final checkInTime = entry.checkInTime;
    String timeOf(DateTime date) => MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(date));

    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(entry.studentName, style: context.textStyles.titleMedium),
          Text(
            [
              l10n.attendanceStatusLabel(entry.status),
              if (checkInTime != null)
                l10n.liveAttendanceCheckedInAt(timeOf(checkInTime)),
            ].join(' · '),
          ),
          if (entry.isManualCorrection) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Icon(
                  Icons.edit_note,
                  size: AppSizes.iconSm,
                  color: context.colors.primary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    switch (entry.correctedAt) {
                      final date? => l10n.liveAttendanceCorrectedAt(
                        timeOf(date),
                      ),
                      null => l10n.liveAttendanceCorrected,
                    },
                    style: context.textStyles.labelMedium?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                value: true,
                label: Text(l10n.liveAttendanceMarkPresent),
              ),
              ButtonSegment(
                value: false,
                label: Text(l10n.liveAttendanceMarkAbsent),
              ),
            ],
            // Nothing is selected until something is recorded. Tapping the
            // selected choice gives an empty selection: nothing to correct.
            emptySelectionAllowed: true,
            selected: {if (entry.status != null) entry.isPresent},
            onSelectionChanged: isSaving
                ? null
                : (selection) {
                    if (selection.isNotEmpty) onCorrect(selection.single);
                  },
          ),
          if (isSaving) const LinearProgressIndicator(),
        ],
      ),
    );
  }
}

extension AttendanceStatusLabel on AppLocalizations {
  /// Name of [status] displayed in the UI; `null` means no check-in yet.
  String attendanceStatusLabel(AttendanceStatus? status) => switch (status) {
    AttendanceStatus.present => attendanceStatusPresent,
    AttendanceStatus.late => attendanceStatusLate,
    AttendanceStatus.absent => attendanceStatusAbsent,
    null => attendanceStatusNone,
  };
}
