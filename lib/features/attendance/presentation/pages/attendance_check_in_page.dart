import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/attendance/presentation/attendance_failure_messages.dart';
import 'package:uniconnect/features/attendance/presentation/cubit/attendance_check_in_cubit.dart';

class AttendanceCheckInPage extends StatelessWidget {
  const AttendanceCheckInPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AttendanceCheckInCubit>(
      create: (_) => getIt<AttendanceCheckInCubit>(),
      child: const AttendanceCheckInView(),
    );
  }
}

class AttendanceCheckInView extends StatefulWidget {
  const AttendanceCheckInView({super.key});

  @override
  State<AttendanceCheckInView> createState() => _AttendanceCheckInViewState();
}

class _AttendanceCheckInViewState extends State<AttendanceCheckInView> {
  final MobileScannerController _controller = MobileScannerController();
  bool _handledCode = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.attendanceScanTitle)),
      body: BlocConsumer<AttendanceCheckInCubit, AttendanceCheckInState>(
        listener: (context, state) {
          if (state is! AttendanceCheckInScanning) {
            _controller.stop();
          } else {
            _handledCode = false;
            _controller.start();
          }
        },
        builder: (context, state) {
          return switch (state) {
            AttendanceCheckInScanning() => Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: _controller,
                  onDetect: (capture) {
                    if (_handledCode) return;
                    final barcode = capture.barcodes
                        .where((item) => item.rawValue != null)
                        .firstOrNull;
                    final value = barcode?.rawValue;
                    if (value == null) return;
                    _handledCode = true;
                    context.read<AttendanceCheckInCubit>().scan(value);
                  },
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    margin: const EdgeInsets.all(AppSpacing.lg),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppSpacing.sm),
                    ),
                    child: Text(
                      l10n.attendanceCheckInScannerHint,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
            AttendanceCheckInVerifying() => const Center(child: AppLoader()),
            AttendanceCheckInSuccessState(:final result) => Center(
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
                      l10n.attendanceCheckInSuccessTitle,
                      textAlign: TextAlign.center,
                      style: context.textStyles.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '${result.courseCode} - ${result.courseName}',
                      textAlign: TextAlign.center,
                      style: context.textStyles.titleMedium,
                    ),
                    if (result.lectureTitle != null &&
                        result.lectureTitle!.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(result.lectureTitle!, textAlign: TextAlign.center),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: l10n.attendanceCheckInScanAgain,
                      variant: AppButtonVariant.outlined,
                      onPressed: () =>
                          context.read<AttendanceCheckInCubit>().reset(),
                    ),
                  ],
                ),
              ),
            ),
            AttendanceCheckInError(:final failure) => Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: AppSizes.iconXl,
                      color: context.colors.error,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.attendanceFailureMessage(
                        failure,
                        AttendanceAction.openSession,
                      ),
                      textAlign: TextAlign.center,
                      style: context.textStyles.bodyLarge,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: l10n.attendanceCheckInTryAgain,
                      onPressed: () =>
                          context.read<AttendanceCheckInCubit>().reset(),
                    ),
                  ],
                ),
              ),
            ),
          };
        },
      ),
    );
  }
}
