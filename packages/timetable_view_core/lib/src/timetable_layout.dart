import 'package:flutter/widgets.dart';
import 'package:timetable_view_core/src/timetable_layout_data.dart';
import 'package:timetable_view_core/src/timetable_layout_delegate.dart';

/// Name of a [TimetableLayout] in each language of the app.
@immutable
class TimetableLayoutLabel {
  const TimetableLayoutLabel({required this.en, required this.hr});

  /// English name, also used for any other language.
  final String en;

  /// Croatian name.
  final String hr;

  /// The name in the language of [locale].
  String resolve(Locale locale) => locale.languageCode == 'hr' ? hr : en;
}

/// A way to show the timetable (list, grid, ...).
///
/// The timetable screen only knows this interface. To add a view, implement
/// it in a new package depending on `timetable_view_core` only, and register
/// it in `core/di/injection.dart` of the app: neither the screen nor the
/// other views change.
abstract interface class TimetableLayout {
  /// Stable identifier, unique among the registered views, e.g. `list`.
  String get id;

  /// Icon of the view in the view picker.
  IconData get icon;

  /// Name of the view in the view picker.
  TimetableLayoutLabel get label;

  /// Draws the entries of [data], never empty: the screen shows its own
  /// empty state.
  ///
  /// The screen wraps the result in a pull-to-refresh: its main vertical
  /// scroll view must use `AlwaysScrollableScrollPhysics`.
  Widget build(
    BuildContext context,
    TimetableLayoutData data,
    TimetableLayoutDelegate delegate,
  );
}
