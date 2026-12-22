import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/router/app_routes.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/presentation/attendance_failure_messages.dart';
import 'package:uniconnect/features/attendance/presentation/cubit/attendance_session_cubit.dart';
import 'package:uniconnect/features/attendance/presentation/widgets/open_session_panel.dart';
import 'package:uniconnect/features/timetable/presentation/widgets/lecture_card.dart';

/// Attendance session screen of professors (SCRUM-37).
class AttendanceSessionPage extends StatelessWidget {
  const AttendanceSessionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AttendanceSessionCubit>(
      create: (_) => getIt<AttendanceSessionCubit>()..load(),
      child: const AttendanceSessionView(),
    );
  }
}

/// UI of the screen; reads the [AttendanceSessionCubit] from the tree.
class AttendanceSessionView extends StatelessWidget {
  const AttendanceSessionView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.attendanceSessionTitle)),
      body: SafeArea(
        child: BlocBuilder<AttendanceSessionCubit, AttendanceSessionState>(
          builder: (context, state) {
            final cubit = context.read<AttendanceSessionCubit>();
            return switch (state) {
              AttendanceSessionLoading() => const Center(child: AppLoader()),
              AttendanceSessionLoadFailure(:final failure) => ErrorState(
                message: l10n.attendanceFailureMessage(
                  failure,
                  AttendanceAction.loadLectures,
                ),
                onRetry: cubit.load,
              ),
              AttendanceSessionLectures(lectures: []) => EmptyState(
                icon: Icons.event_busy_outlined,
                title: l10n.attendanceSessionNoLectureTitle,
                message: l10n.attendanceSessionNoLectureMessage,
              ),
              final AttendanceSessionLectures lectures => _TodayLectures(
                state: lectures,
              ),
              final AttendanceSessionOpen open => OpenSessionPanel(state: open),
              AttendanceSessionClosed(:final session) => _SessionClosed(
                session: session,
                onBack: cubit.backToLectures,
              ),
            };
          },
        ),
      ),
    );
  }
}

class _TodayLectures extends StatelessWidget {
  const _TodayLectures({required this.state});

  final AttendanceSessionLectures state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = state.failure;
    final cubit = context.read<AttendanceSessionCubit>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.isOpening) const LinearProgressIndicator(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(
                l10n.attendanceSessionChooseLecture,
                style: context.textStyles.bodyLarge,
              ),
              if (failure != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.attendanceFailureMessage(
                    failure,
                    AttendanceAction.openSession,
                  ),
                  style: context.textStyles.bodyMedium?.copyWith(
                    color: context.colors.error,
                  ),
                ),
              ],
              for (final lecture in state.lectures) ...[
                const SizedBox(height: AppSpacing.sm),
                LectureCard(
                  lecture: lecture,
                  onTap: state.isOpening ? null : () => cubit.open(lecture),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SessionClosed extends StatelessWidget {
  const _SessionClosed({required this.session, required this.onBack});

  final AttendanceSession session;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: AppSizes.iconXl,
              color: context.semanticColors.success.color,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.attendanceSessionClosedTitle,
              textAlign: TextAlign.center,
              style: context.textStyles.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l10n.liveAttendanceOpen,
              icon: Icons.groups_outlined,
              variant: AppButtonVariant.secondary,
              onPressed: () =>
                  context.push(AppRoutes.liveAttendance, extra: session),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.attendanceSessionBackToLectures,
              variant: AppButtonVariant.outlined,
              onPressed: onBack,
            ),
          ],
        ),
      ),
    );
  }
}
