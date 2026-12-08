import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/presentation/cubit/lecture_details_cubit.dart';
import 'package:uniconnect/features/timetable/presentation/widgets/lecture_formatting.dart';
import 'package:uniconnect/features/timetable/presentation/widgets/lecture_status_badge.dart';

/// Details of the lecture [lectureId]: course, professor, room, time and
/// status, with the reason of a cancellation or the former time and room of
/// a moved lecture. Provides its [LectureDetailsCubit] from get_it.
class LectureDetailsPage extends StatelessWidget {
  const LectureDetailsPage({super.key, required this.lectureId});

  final String lectureId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LectureDetailsCubit>(
      create: (_) => getIt<LectureDetailsCubit>()..load(lectureId),
      child: LectureDetailsView(lectureId: lectureId),
    );
  }
}

/// UI of the lecture details. Reads the [LectureDetailsCubit] from the
/// widget tree, which makes it easy to test with a mocked cubit.
class LectureDetailsView extends StatelessWidget {
  const LectureDetailsView({super.key, required this.lectureId});

  final String lectureId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lecture')),
      body: BlocBuilder<LectureDetailsCubit, LectureDetailsState>(
        builder: (context, state) {
          return switch (state) {
            LectureDetailsLoading() => const AppLoader(),
            LectureDetailsNotFound(:final message) => EmptyState(
              icon: Icons.event_busy_outlined,
              title: 'Lecture not found',
              message: message,
            ),
            LectureDetailsError(:final message) => ErrorState(
              message: message,
              onRetry: () =>
                  context.read<LectureDetailsCubit>().load(lectureId),
            ),
            LectureDetailsLoaded(:final lecture) => _LectureDetails(lecture),
          };
        },
      ),
    );
  }
}

class _LectureDetails extends StatelessWidget {
  const _LectureDetails(this.lecture);

  final Lecture lecture;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textStyles = context.textStyles;
    final semantic = context.semanticColors;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text(
          lecture.courseCode,
          style: textStyles.labelLarge?.copyWith(color: colors.primary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          header: true,
          child: Text(lecture.courseName, style: textStyles.headlineSmall),
        ),
        if (lecture.title case final title?) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            title,
            style: textStyles.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: LectureStatusBadge(status: lecture.status),
        ),
        if (lecture.isCancelled) ...[
          const SizedBox(height: AppSpacing.md),
          _Notice(
            color: semantic.error,
            icon: Icons.event_busy_outlined,
            title: 'This lecture is cancelled',
            lines: [lecture.cancellationReason ?? 'No reason was given.'],
          ),
        ],
        if (lecture.isMoved) ...[
          const SizedBox(height: AppSpacing.md),
          _Notice(
            color: semantic.warning,
            icon: Icons.update,
            title: 'This lecture was moved',
            lines: switch (lecture.previousDetails) {
              final previous? => [
                'Previously: ${context.fullDate(previous.startTime)}',
                '${context.timeRange(previous.startTime, previous.endTime)}'
                    ' · ${previous.room}',
              ],
              null => const ['Its previous time and room are not known.'],
            },
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        AppCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            children: [
              _InfoTile(
                icon: Icons.event_outlined,
                label: 'Date',
                value: context.fullDate(lecture.startTime),
              ),
              _InfoTile(
                icon: Icons.schedule,
                label: 'Time',
                value: context.timeRange(lecture.startTime, lecture.endTime),
              ),
              _InfoTile(
                icon: Icons.room_outlined,
                label: 'Room',
                value: lecture.room,
              ),
              _InfoTile(
                icon: Icons.person_outline,
                label: 'Professor',
                value: lecture.professorName,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One fact about the lecture: a [label] above its [value].
class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: ListTile(
        leading: Icon(icon, color: context.colors.onSurfaceVariant),
        title: Text(
          label,
          style: context.textStyles.labelMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        subtitle: Text(
          value,
          style: context.textStyles.bodyLarge?.copyWith(
            color: context.colors.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Coloured box explaining a change of the lecture.
class _Notice extends StatelessWidget {
  const _Notice({
    required this.color,
    required this.icon,
    required this.title,
    required this.lines,
  });

  final SemanticColor color;
  final IconData icon;
  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final textStyles = context.textStyles;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.container,
        borderRadius: AppRadius.mdAll,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color.onContainer),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textStyles.titleSmall?.copyWith(
                      color: color.onContainer,
                    ),
                  ),
                  for (final line in lines) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      line,
                      style: textStyles.bodyMedium?.copyWith(
                        color: color.onContainer,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
