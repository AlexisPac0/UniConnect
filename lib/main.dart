import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uniconnect/app.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/l10n/locale_controller.dart';
import 'package:uniconnect/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:uniconnect/features/profile/presentation/session/session_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // No explicit options: on Android the configuration comes from
  // android/app/google-services.json (on iOS, GoogleService-Info.plist).
  // Those files are not committed, see "Run the app" in README.md.
  await Firebase.initializeApp();
  configureDependencies();
  // Before the first frame, so the app does not flash in another language.
  await getIt<LocaleController>().load();
  getIt<SessionController>().start();
  getIt<NotificationController>().start();
  runApp(
    UniConnectApp(
      router: getIt<GoRouter>(),
      localeController: getIt<LocaleController>(),
    ),
  );
}
