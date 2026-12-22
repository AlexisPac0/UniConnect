import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/presentation/attendance_failure_messages.dart';
import 'package:uniconnect/features/attendance/presentation/cubit/live_attendance_cubit.dart';
import 'package:uniconnect/features/attendance/presentation/widgets/attendance_entry_card.dart';

/// Who is present in a session, live, with manual corrections (SCRUM-42).
///
/// Apart from the screen with the QR code, which is shown to the students.
class LiveAttendancePage extends StatelessWidget {
  const LiveAttendancePage({super.key, required this.session});

  final AttendanceSession session;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LiveAttendanceCubit>(
      create: (_) => getIt<LiveAttendanceCubit>(param1: session)..watch(),
      child: const LiveAttendanceView(),
    );
  }
}

/// UI of the screen; reads the [LiveAttendanceCubit] from the tree.
class LiveAttendanceView extends StatelessWidget {
  const LiveAttendanceView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.liveAttendanceTitle)),
      body: SafeArea(
        child: BlocConsumer<LiveAttendanceCubit, LiveAttendanceState>(
          listenWhen: (_, state) =>
              state is LiveAttendanceLoaded && state.failure != null,
          listener: (context, state) {
            if (state case LiveAttendanceLoaded(:final failure?)) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      l10n.attendanceFailureMessage(
                        failure,
                        AttendanceAction.correctEntry,
                      ),
                    ),
                  ),
                );
            }
          },
          builder: (context, state) => switch (state) {
            LiveAttendanceLoading() => const Center(child: AppLoader()),
            LiveAttendanceLoadFailure(:final failure) => ErrorState(
              message: l10n.attendanceFailureMessage(
                failure,
                AttendanceAction.watchEntries,
              ),
              onRetry: context.read<LiveAttendanceCubit>().watch,
            ),
            final LiveAttendanceLoaded loaded => _Attendance(state: loaded),
          },
        ),
      ),
    );
  }
}

class _Attendance extends StatelessWidget {
  const _Attendance({required this.state});

  final LiveAttendanceLoaded state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<LiveAttendanceCubit>();
    final attendance = state.attendance;
    final entries = attendance.entries;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.isOffline) const _OfflineBanner(),
        Expanded(
          child: entries.isEmpty
              ? EmptyState(
                  icon: Icons.group_off_outlined,
                  title: l10n.liveAttendanceEmptyTitle,
                  message: l10n.liveAttendanceEmptyMessage,
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: entries.length + 1,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Text(
                        l10n.liveAttendanceCount(
                          attendance.presentCount,
                          entries.length,
                        ),
                        style: context.textStyles.titleLarge,
                      );
                    }
                    final entry = entries[index - 1];
                    return AttendanceEntryCard(
                      key: ValueKey(entry.studentId),
                      entry: entry,
                      isSaving: state.savingStudentIds.contains(
                        entry.studentId,
                      ),
                      onCorrect: (isPresent) =>
                          cubit.correct(entry, isPresent: isPresent),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors.warning;

    return ColoredBox(
      color: colors.container,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Icon(
              Icons.cloud_off,
              size: AppSizes.iconSm,
              color: colors.onContainer,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                context.l10n.liveAttendanceOffline,
                style: context.textStyles.bodySmall?.copyWith(
                  color: colors.onContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
