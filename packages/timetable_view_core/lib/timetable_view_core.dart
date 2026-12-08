/// Contract between the UniConnect timetable screen and its views.
///
/// The screen depends only on this library. Each view (list, grid, ...) is a
/// [TimetableLayout] in its own package, registered once in the composition
/// root of the app.
library;

export 'src/timetable_entry.dart';
export 'src/timetable_layout.dart';
export 'src/timetable_layout_data.dart';
export 'src/timetable_layout_delegate.dart';
export 'src/timetable_layouts.dart';
export 'src/timetable_tokens.dart';
