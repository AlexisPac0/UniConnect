import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/l10n/app_localizations.dart';

/// Localized messages of the failures declared in `core`.
///
/// `AppFailure.message` is an English description for developers; the UI
/// always shows the message returned here. Features handle their own
/// failures first, then fall back to [failureMessage]:
///
/// ```dart
/// String courseFailureMessage(AppLocalizations l10n, AppFailure failure) {
///   return switch (failure) {
///     CourseCodeTakenFailure() => l10n.coursesErrorCodeTaken,
///     _ => l10n.failureMessage(failure),
///   };
/// }
/// ```
extension FailureMessages on AppLocalizations {
  /// [unexpected] says what could not be done ("Could not load the
  /// courses."); it replaces the generic message of an [UnexpectedFailure]
  /// and of any failure not handled here.
  String failureMessage(AppFailure failure, {String? unexpected}) {
    return switch (failure) {
      NetworkFailure() => errorNetwork,
      NotFoundFailure() => errorNotFound,
      PermissionFailure() => errorPermission,
      SignedOutFailure() => errorSignedOut,
      _ => unexpected ?? errorUnexpected,
    };
  }
}
