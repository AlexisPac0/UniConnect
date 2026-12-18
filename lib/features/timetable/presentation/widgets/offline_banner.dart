import 'package:flutter/material.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/features/timetable/presentation/widgets/lecture_formatting.dart';

/// Tells that the timetable is shown without network and may be outdated,
/// with the date of its last synchronisation when it is known.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.lastSyncedAt});

  final DateTime? lastSyncedAt;

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors.warning;
    final l10n = context.l10n;
    final message = switch (lastSyncedAt) {
      final date? => l10n.timetableOffline(context.dateAndTime(date)),
      null => l10n.timetableOfflineUnknownDate,
    };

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
                message,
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
