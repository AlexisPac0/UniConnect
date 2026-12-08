import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/auth/domain/usecases/send_password_reset_email.dart';

part 'password_reset_state.dart';

/// State of the "Forgot password" dialog.
class PasswordResetCubit extends Cubit<PasswordResetState> {
  PasswordResetCubit(this._sendPasswordResetEmail)
    : super(const PasswordResetInitial());

  final SendPasswordResetEmail _sendPasswordResetEmail;

  /// Sends the reset email to [email]. Does nothing while a request is
  /// running or once the email has been sent.
  Future<void> send(String email) async {
    if (state is PasswordResetSending || state is PasswordResetSent) return;

    emit(const PasswordResetSending());
    final result = await _sendPasswordResetEmail(email);
    if (isClosed) return;
    emit(switch (result) {
      Success() => PasswordResetSent(email.trim()),
      Failure(:final failure) => PasswordResetFailure(failure),
    });
  }
}
