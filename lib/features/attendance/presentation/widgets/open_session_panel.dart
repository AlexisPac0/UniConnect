import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/router/app_routes.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/attendance/presentation/attendance_failure_messages.dart';
import 'package:uniconnect/features/attendance/presentation/cubit/attendance_session_cubit.dart';
import 'package:uniconnect/features/timetable/presentation/widgets/lecture_formatting.dart';

/// What the professor sees while the session is open.
class OpenSessionPanel extends StatelessWidget {
  const OpenSessionPanel({super.key, required this.state});

  final AttendanceSessionOpen state;

  Future<void> _confirmClose(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<AttendanceSessionCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.attendanceSessionCloseConfirmTitle),
        content: Text(l10n.attendanceSessionCloseConfirmMessage),
        actions: [
          AppButton(
            label: l10n.commonCancel,
            variant: AppButtonVariant.text,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButton(
            label: l10n.attendanceSessionCloseConfirm,
            variant: AppButtonVariant.destructive,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await cubit.closeSession();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lecture = state.lecture;
    final failure = state.failure;
    final token = state.qrToken;
    final seconds = state.qrSecondsRemaining;
    final openedAt = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(state.session.openedAt));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.attendanceSessionOpenTitle,
                  style: context.textStyles.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${lecture.courseCode} - ${lecture.courseName}',
                  style: context.textStyles.titleMedium,
                ),
                Text(
                  '${context.timeRange(lecture.startTime, lecture.endTime)}'
                  ' · ${lecture.room}',
                ),
                Text(l10n.attendanceSessionOpenedAt(openedAt)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (state.isQrLoading) const Center(child: AppLoader()),
          if (token != null && seconds != null) ...[
            Center(
              child: QrImageView(
                key: ValueKey(token),
                data: token,
                size: 240,
                backgroundColor: const ColorScheme.light().surface,
              ),
            ),
            Text(
              l10n.attendanceQrCountdown(seconds),
              textAlign: TextAlign.center,
              style: context.textStyles.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (state.qrFailure != null) ...[
            Text(
              l10n.attendanceQrError,
              textAlign: TextAlign.center,
              style: context.textStyles.bodyMedium?.copyWith(
                color: context.colors.error,
              ),
            ),
            AppButton(
              label: l10n.commonRetry,
              onPressed: context.read<AttendanceSessionCubit>().retryQr,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Text(l10n.attendanceSessionOpenHint, textAlign: TextAlign.center),
          if (failure != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.attendanceFailureMessage(
                failure,
                AttendanceAction.closeSession,
              ),
              textAlign: TextAlign.center,
              style: context.textStyles.bodyMedium?.copyWith(
                color: context.colors.error,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l10n.liveAttendanceOpen,
            icon: Icons.groups_outlined,
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
            onPressed: () =>
                context.push(AppRoutes.liveAttendance, extra: state.session),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.attendanceSessionClose,
            icon: Icons.stop_circle_outlined,
            variant: AppButtonVariant.destructive,
            isFullWidth: true,
            isLoading: state.isClosing,
            onPressed: () => _confirmClose(context),
          ),
        ],
      ),
    );
  }
}
