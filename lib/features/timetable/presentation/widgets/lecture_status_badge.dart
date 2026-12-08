import 'package:flutter/material.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';

/// Small coloured label showing the [status] of a lecture: neutral for
/// scheduled, warning for moved, error for cancelled.
class LectureStatusBadge extends StatelessWidget {
  const LectureStatusBadge({super.key, required this.status});

  final LectureStatus status;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final (icon, background, foreground) = switch (status) {
      LectureStatus.scheduled => (
        Icons.event_available_outlined,
        context.colors.secondaryContainer,
        context.colors.onSecondaryContainer,
      ),
      LectureStatus.moved => (
        Icons.update,
        semantic.warning.container,
        semantic.warning.onContainer,
      ),
      LectureStatus.cancelled => (
        Icons.event_busy_outlined,
        semantic.error.container,
        semantic.error.onContainer,
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.smAll,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: AppSizes.iconXs, color: foreground),
            const SizedBox(width: AppSpacing.xs),
            Text(
              context.l10n.lectureStatusLabel(status),
              style: context.textStyles.labelMedium?.copyWith(
                color: foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension LectureStatusLabel on AppLocalizations {
  /// Name of [status] displayed in the UI.
  String lectureStatusLabel(LectureStatus status) => switch (status) {
    LectureStatus.scheduled => lectureStatusScheduled,
    LectureStatus.moved => lectureStatusMoved,
    LectureStatus.cancelled => lectureStatusCancelled,
  };
}
