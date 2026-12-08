import 'package:timetable_view_core/src/timetable_layout.dart';

/// The registered timetable views, in the order of the view picker. The
/// first one is the default view.
class TimetableLayouts {
  /// Throws an [ArgumentError] if [layouts] is empty or two of them share an
  /// id.
  TimetableLayouts(List<TimetableLayout> layouts)
    : all = List.unmodifiable(layouts) {
    if (all.isEmpty) {
      throw ArgumentError.value(layouts, 'layouts', 'must not be empty');
    }
    final ids = <String>{};
    for (final layout in all) {
      if (!ids.add(layout.id)) {
        throw ArgumentError.value(
          layout.id,
          'layouts',
          'two views have the same id',
        );
      }
    }
  }

  final List<TimetableLayout> all;

  /// The view shown when the user has not picked one.
  TimetableLayout get defaultLayout => all.first;

  /// The view with [id], or the [defaultLayout] if there is none.
  TimetableLayout byId(String? id) {
    for (final layout in all) {
      if (layout.id == id) return layout;
    }
    return defaultLayout;
  }
}
