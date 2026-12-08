import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/l10n/locale_controller.dart';
import 'package:uniconnect/core/l10n/locale_resolution.dart';
import 'package:uniconnect/core/theme/app_theme.dart';

class UniConnectApp extends StatelessWidget {
  const UniConnectApp({
    super.key,
    required this.router,
    required this.localeController,
  });

  final GoRouter router;

  /// Rebuilds the app in the language picked in the settings.
  final LocaleController localeController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: localeController,
      builder: (context, _) => MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.appTitle,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        // `null` follows the device: the callback below then picks the
        // language among the device ones.
        locale: localeController.preferredLocale,
        localeListResolutionCallback: _resolveDeviceLocale,
        supportedLocales: AppLocalizations.supportedLocales,
        // The app's texts plus the Material, Cupertino and widgets ones.
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    );
  }
}

Locale _resolveDeviceLocale(List<Locale>? deviceLocales, Iterable<Locale> _) {
  return resolveAppLocale(deviceLocales: deviceLocales);
}
