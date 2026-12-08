import 'package:flutter/foundation.dart';

/// Whether a [TimetableEntry] takes place as planned.
enum TimetableEntryStatus {
  /// Takes place as planned.
  scheduled,

  /// Its room or time changed.
  moved,

  /// Does not take place, but stays visible in the timetable.
  cancelled,
}

/// A lecture as a timetable view sees it: what to draw, nothing more.
///
/// The app maps its own lectures to entries; a view never knows where they
/// come from. [id] is the one of the lecture, so that the app can find it
/// again in the callbacks of the [TimetableLayoutDelegate].
@immutable
class TimetableEntry {
  const TimetableEntry({
    required this.id,
    required this.courseCode,
    required this.courseName,
    required this.room,
    required this.start,
    required this.end,
    this.status = TimetableEntryStatus.scheduled,
  });

  final String id;

  /// e.g. `CS302`.
  final String courseCode;

  /// e.g. `Mobile Application Development`.
  final String courseName;

  /// e.g. `Lab B2`.
  final String room;

  /// Local start time.
  final DateTime start;

  /// Local end time, after [start].
  final DateTime end;

  final TimetableEntryStatus status;

  bool get isCancelled => status == TimetableEntryStatus.cancelled;

  bool get isMoved => status == TimetableEntryStatus.moved;

  /// Midnight of the day the entry starts.
  DateTime get day => DateTime(start.year, start.month, start.day);

  /// Whether both entries share some time (touching ends do not overlap).
  bool overlaps(TimetableEntry other) {
    return start.isBefore(other.end) && other.start.isBefore(end);
  }

  @override
  bool operator ==(Object other) {
    return other is TimetableEntry &&
        other.id == id &&
        other.courseCode == courseCode &&
        other.courseName == courseName &&
        other.room == room &&
        other.start == start &&
        other.end == end &&
        other.status == status;
  }

  @override
  int get hashCode =>
      Object.hash(id, courseCode, courseName, room, start, end, status);

  @override
  String toString() => 'TimetableEntry($id, $courseCode, $start – $end)';
}
