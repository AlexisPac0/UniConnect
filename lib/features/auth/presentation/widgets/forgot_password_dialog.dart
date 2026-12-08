import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/auth/presentation/auth_failure_messages.dart';
import 'package:uniconnect/features/auth/presentation/cubit/password_reset_cubit.dart';

/// Opens the "Forgot password" dialog, with [initialEmail] already typed in.
Future<void> showForgotPasswordDialog(
  BuildContext context, {
  String initialEmail = '',
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => BlocProvider<PasswordResetCubit>(
      create: (_) => getIt<PasswordResetCubit>(),
      child: ForgotPasswordDialog(initialEmail: initialEmail),
    ),
  );
}

/// Asks for the user's email and sends them a password reset link
/// (SCRUM-27). Reads the [PasswordResetCubit] from the widget tree.
class ForgotPasswordDialog extends StatefulWidget {
  const ForgotPasswordDialog({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  late final TextEditingController _emailController = TextEditingController(
    text: widget.initialEmail.trim(),
  );

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _send() {
    context.read<PasswordResetCubit>().send(_emailController.text);
  }

  void _close() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<PasswordResetCubit, PasswordResetState>(
      builder: (context, state) {
        if (state is PasswordResetSent) {
          return AlertDialog(
            icon: const Icon(Icons.mark_email_read_outlined),
            title: Text(l10n.passwordResetSentTitle),
            content: Text(l10n.passwordResetSentMessage(state.email)),
            actions: [
              AppButton(
                label: l10n.passwordResetBackToSignIn,
                variant: AppButtonVariant.text,
                onPressed: _close,
              ),
            ],
          );
        }

        final isSending = state is PasswordResetSending;
        final errorMessage = switch (state) {
          PasswordResetFailure(:final failure) =>
            l10n.passwordResetFailureMessage(failure),
          _ => null,
        };

        return AlertDialog(
          title: Text(l10n.passwordResetTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.passwordResetMessage),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _emailController,
                enabled: !isSending,
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.send,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  labelText: l10n.loginEmailLabel,
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: const OutlineInputBorder(),
                  errorText: errorMessage,
                ),
              ),
            ],
          ),
          actions: [
            AppButton(
              label: l10n.commonCancel,
              variant: AppButtonVariant.text,
              onPressed: isSending ? null : _close,
            ),
            AppButton(
              label: l10n.passwordResetSend,
              isLoading: isSending,
              onPressed: _send,
            ),
          ],
        );
      },
    );
  }
}
