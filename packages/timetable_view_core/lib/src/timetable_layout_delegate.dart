import 'package:flutter/widgets.dart';
import 'package:timetable_view_core/src/timetable_entry.dart';

/// What the app gives to a [TimetableLayout]: its widgets, texts and
/// actions.
///
/// A view draws the layout; everything that belongs to the app (the lecture
/// card, the actions of a professor, translations, navigation) comes from
/// here, so that a view needs no dependency on the app.
abstract interface class TimetableLayoutDelegate {
  /// The full card of [entry], with the notices and actions of the user.
  /// Meant for views that have room for it, such as a list.
  Widget buildEntry(BuildContext context, TimetableEntry entry);

  /// Shown above the entries, e.g. the error of a failed action; `null` when
  /// there is nothing to show.
  Widget? buildBanner(BuildContext context);

  /// Name of [day] in a heading, e.g. `Today · Wed, Dec 2`.
  String dayLabel(BuildContext context, DateTime day);

  /// e.g. `9:00 AM – 10:30 AM`, in the format of the app.
  String timeRangeLabel(BuildContext context, DateTime start, DateTime end);

  /// Name of [status] shown to the user, e.g. `Cancelled`.
  String statusLabel(BuildContext context, TimetableEntryStatus status);

  /// Opens the details of [entry].
  void openEntry(BuildContext context, TimetableEntry entry);
}
