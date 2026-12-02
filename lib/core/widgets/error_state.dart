import 'package:flutter/material.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/core/widgets/empty_state.dart';

/// Centered error message with an optional retry button. The error
/// counterpart of [EmptyState], with the same layout.
///
/// The retry button is shown only when [onRetry] is set.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    this.title,
    this.onRetry,
    this.retryLabel,
  });

  final String message;

  /// Defaults to the translated "Something went wrong".
  final String? title;
  final VoidCallback? onRetry;

  /// Defaults to the translated "Retry".
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EmptyState(
      title: title ?? l10n.errorTitle,
      message: message,
      illustration: Icon(
        Icons.error_outline,
        size: AppSizes.iconLg,
        color: context.colors.error,
      ),
      actionLabel: retryLabel ?? l10n.commonRetry,
      onAction: onRetry,
    );
  }
}
