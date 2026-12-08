import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/features/auth/presentation/auth_failure_messages.dart';
import 'package:uniconnect/features/auth/presentation/cubit/sign_out_cubit.dart';

/// "Log out" button for an `AppBar`. Provides its [SignOutCubit] from get_it.
///
/// It never navigates: once signed out, Firebase Auth emits `null`, the
/// `SessionController` signs the `AppSession` out, and the router, which
/// listens to the session, redirects to the login screen.
class SignOutButton extends StatelessWidget {
  const SignOutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SignOutCubit>(
      create: (_) => getIt<SignOutCubit>(),
      child: const SignOutButtonView(),
    );
  }
}

/// UI of [SignOutButton]. Reads the [SignOutCubit] from the widget tree, which
/// makes it easy to test with a mocked cubit.
class SignOutButtonView extends StatelessWidget {
  const SignOutButtonView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SignOutCubit, SignOutState>(
      listenWhen: (_, state) => state is SignOutError,
      listener: (context, state) {
        if (state is! SignOutError) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(context.l10n.signOutFailureMessage(state.failure)),
            ),
          );
      },
      builder: (context, state) {
        return IconButton(
          tooltip: context.l10n.logoutAction,
          icon: const Icon(Icons.logout),
          onPressed: state is SignOutInProgress
              ? null
              : () => _confirmAndSignOut(context),
        );
      },
    );
  }

  Future<void> _confirmAndSignOut(BuildContext context) async {
    final cubit = context.read<SignOutCubit>();
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.logoutDialogTitle),
        content: Text(l10n.logoutDialogMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.logoutAction),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await cubit.signOut();
  }
}
