import 'package:flutter/widgets.dart';

/// Spacing for timetable views: the 4 dp scale of `AppSpacing` in the app,
/// which views cannot import. Colours and text styles come from the theme
/// (`Theme.of(context)`).
abstract final class TimetableSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
}

/// Corner radius for timetable views, as `AppRadius` in the app.
abstract final class TimetableRadius {
  static const double sm = 8;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
}
