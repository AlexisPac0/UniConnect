import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/attendance/domain/entities/geo_location.dart';
import 'package:uniconnect/features/attendance/domain/failures/check_in_location_failures.dart';
import 'package:uniconnect/features/attendance/domain/usecases/open_location_settings.dart';
import 'package:uniconnect/features/attendance/presentation/check_in_location_messages.dart';
import 'package:uniconnect/features/attendance/presentation/cubit/check_in_location_cubit.dart';

/// Builds the check-in screen with the verified position of the student.
typedef VerifiedLocationBuilder =
    Widget Function(BuildContext context, GeoLocation location);

/// Shows the check-in screen only to a student who is in the faculty area
/// (SCRUM-40). Otherwise explains what to do.
class CheckInLocationGate extends StatelessWidget {
  const CheckInLocationGate({super.key, required this.builder});

  final VerifiedLocationBuilder builder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CheckInLocationCubit>(
      create: (_) => getIt<CheckInLocationCubit>()..start(),
      child: CheckInLocationView(builder: builder),
    );
  }
}

/// UI of the gate; reads the [CheckInLocationCubit] from the tree.
class CheckInLocationView extends StatelessWidget {
  const CheckInLocationView({super.key, required this.builder});

  final VerifiedLocationBuilder builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CheckInLocationCubit, CheckInLocationState>(
      builder: (context, state) {
        if (state is CheckInLocationVerified) {
          return builder(context, state.location);
        }
        final l10n = context.l10n;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.attendanceScanTitle)),
          body: SafeArea(
            child: switch (state) {
              CheckInLocationExplanation() => EmptyState(
                icon: Icons.location_on_outlined,
                title: l10n.checkInLocationExplanationTitle,
                message: l10n.checkInLocationExplanationMessage,
                actionLabel: l10n.checkInLocationContinue,
                onAction: context
                    .read<CheckInLocationCubit>()
                    .requestPermission,
              ),
              CheckInLocationRefused(:final failure) => _Refused(
                failure: failure,
              ),
              _ => const Center(child: AppLoader()),
            },
          ),
        );
      },
    );
  }
}

class _Refused extends StatelessWidget {
  const _Refused({required this.failure});

  final AppFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<CheckInLocationCubit>();
    final settings = switch (failure) {
      LocationPermissionBlockedFailure() || ApproximateLocationFailure() => (
        l10n.checkInLocationOpenAppSettings,
        LocationSettingsTarget.app,
      ),
      LocationDisabledFailure() => (
        l10n.checkInLocationOpenDeviceSettings,
        LocationSettingsTarget.device,
      ),
      _ => null,
    };

    return Column(
      children: [
        Expanded(
          child: ErrorState(
            title: l10n.checkInLocationRefusedTitle,
            message: l10n.checkInLocationMessage(failure),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              if (settings case (final label, final target)) ...[
                AppButton(
                  label: label,
                  isFullWidth: true,
                  onPressed: () => cubit.openSettings(target),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              AppButton(
                label: l10n.commonRetry,
                variant: settings == null
                    ? AppButtonVariant.primary
                    : AppButtonVariant.outlined,
                isFullWidth: true,
                onPressed: cubit.retry,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
