import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/features/auth/domain/failures/auth_failures.dart';
import 'package:uniconnect/features/auth/presentation/cubit/password_reset_cubit.dart';
import 'package:uniconnect/features/auth/presentation/widgets/forgot_password_dialog.dart';
import 'package:uniconnect/l10n/app_localizations.dart';

class MockPasswordResetCubit extends MockCubit<PasswordResetState>
    implements PasswordResetCubit {}

void main() {
  late MockPasswordResetCubit cubit;

  setUp(() {
    cubit = MockPasswordResetCubit();
    when(() => cubit.send(any())).thenAnswer((_) async {});
  });

  tearDown(() => getIt.reset());

  Finder emailField() => find.widgetWithText(TextField, 'Email');

  Future<void> pumpDialog(
    WidgetTester tester,
    PasswordResetState state, {
    String initialEmail = '',
  }) async {
    when(() => cubit.state).thenReturn(state);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: BlocProvider<PasswordResetCubit>.value(
            value: cubit,
            child: ForgotPasswordDialog(initialEmail: initialEmail),
          ),
        ),
      ),
    );
  }

  testWidgets('starts with the email typed on the login screen', (
    tester,
  ) async {
    await pumpDialog(
      tester,
      const PasswordResetInitial(),
      initialEmail: ' student@foi.hr',
    );

    expect(find.text('Reset your password'), findsOneWidget);
    expect(
      tester.widget<TextField>(emailField()).controller!.text,
      'student@foi.hr',
    );
  });

  testWidgets('sends the link to the email in the field', (tester) async {
    await pumpDialog(tester, const PasswordResetInitial());

    await tester.enterText(emailField(), 'student@foi.hr');
    await tester.tap(find.text('Send link'));

    verify(() => cubit.send('student@foi.hr')).called(1);
  });

  testWidgets('disables the field and shows progress while sending', (
    tester,
  ) async {
    await pumpDialog(tester, const PasswordResetSending());

    expect(tester.widget<TextField>(emailField()).enabled, isFalse);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the failure message under the field', (tester) async {
    await pumpDialog(tester, const PasswordResetFailure(InvalidEmailFailure()));

    expect(find.text('Please enter a valid email address.'), findsOneWidget);
  });

  testWidgets('confirms that the email was sent', (tester) async {
    await pumpDialog(tester, const PasswordResetSent('student@foi.hr'));

    expect(find.text('Check your inbox'), findsOneWidget);
    expect(find.textContaining('student@foi.hr'), findsOneWidget);
    expect(emailField(), findsNothing);
  });

  testWidgets('showForgotPasswordDialog gets its cubit from get_it', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(const PasswordResetInitial());
    getIt.registerFactory<PasswordResetCubit>(() => cubit);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                showForgotPasswordDialog(context, initialEmail: 'a@foi.hr'),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(ForgotPasswordDialog), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.byType(ForgotPasswordDialog), findsNothing);
  });
}
