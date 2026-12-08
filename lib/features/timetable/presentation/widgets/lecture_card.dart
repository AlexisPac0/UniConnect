import 'package:flutter/material.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/presentation/widgets/lecture_formatting.dart';
import 'package:uniconnect/features/timetable/presentation/widgets/lecture_status_badge.dart';

/// A lecture in the timetable: its time, course and room, with a badge when
/// it was moved or cancelled. A cancelled lecture has its time struck
/// through.
class LectureCard extends StatelessWidget {
  const LectureCard({super.key, required this.lecture, this.onTap});

  final Lecture lecture;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textStyles = context.textStyles;
    final secondary = textStyles.bodyMedium?.copyWith(
      color: colors.onSurfaceVariant,
    );

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.timeRange(lecture.startTime, lecture.endTime),
                        style: textStyles.labelLarge?.copyWith(
                          decoration: lecture.isCancelled
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                    if (lecture.status != LectureStatus.scheduled)
                      LectureStatusBadge(status: lecture.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  lecture.courseName,
                  style: textStyles.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Text(
                      lecture.courseCode,
                      style: textStyles.labelLarge?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Icon(
                      Icons.room_outlined,
                      size: AppSizes.iconXs,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        lecture.room,
                        style: secondary,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
          ],
        ],
      ),
    );
  }
}
