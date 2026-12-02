import 'package:flutter/widgets.dart';
import 'package:uniconnect/l10n/app_localizations.dart';

export 'package:uniconnect/core/l10n/failure_messages.dart';
export 'package:uniconnect/l10n/app_localizations.dart';

/// Shortcut to the translations: `Text(context.l10n.settingsTitle)`.
///
/// Every text shown to the user comes from `lib/l10n/app_<locale>.arb`; see
/// "Translations" in CONTRIBUTING.md.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
