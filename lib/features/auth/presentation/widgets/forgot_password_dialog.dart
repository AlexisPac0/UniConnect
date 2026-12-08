import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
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
    return BlocBuilder<PasswordResetCubit, PasswordResetState>(
      builder: (context, state) {
        if (state is PasswordResetSent) {
          return AlertDialog(
            icon: const Icon(Icons.mark_email_read_outlined),
            title: const Text('Check your inbox'),
            content: Text(
              'If an account exists for ${state.email}, you will receive an '
              'email with a link to reset your password.',
            ),
            actions: [
              AppButton(
                label: 'Back to sign in',
                variant: AppButtonVariant.text,
                onPressed: _close,
              ),
            ],
          );
        }

        final isSending = state is PasswordResetSending;
        final errorMessage = switch (state) {
          PasswordResetFailure(:final message) => message,
          _ => null,
        };

        return AlertDialog(
          title: const Text('Reset your password'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Enter your email and we will send you a link to choose a '
                'new password.',
              ),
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
                  labelText: 'Email',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: const OutlineInputBorder(),
                  errorText: errorMessage,
                ),
              ),
            ],
          ),
          actions: [
            AppButton(
              label: 'Cancel',
              variant: AppButtonVariant.text,
              onPressed: isSending ? null : _close,
            ),
            AppButton(
              label: 'Send link',
              isLoading: isSending,
              onPressed: _send,
            ),
          ],
        );
      },
    );
  }
}
