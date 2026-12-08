import 'package:flutter/material.dart';
import 'package:timetable_view_core/timetable_view_core.dart';

/// A [TimetableLayoutDelegate] with plain texts, recording the opened
/// entries, to test a view without the app.
class FakeLayoutDelegate implements TimetableLayoutDelegate {
  FakeLayoutDelegate({this.banner});

  final Widget? banner;
  final opened = <String>[];

  @override
  Widget buildEntry(BuildContext context, TimetableEntry entry) {
    return Text('card ${entry.id}', key: ValueKey('card-${entry.id}'));
  }

  @override
  Widget? buildBanner(BuildContext context) => banner;

  @override
  String dayLabel(BuildContext context, DateTime day) {
    return 'day ${day.month}-${day.day}';
  }

  @override
  String timeRangeLabel(BuildContext context, DateTime start, DateTime end) {
    return '${start.hour}:${start.minute} – ${end.hour}:${end.minute}';
  }

  @override
  String statusLabel(BuildContext context, TimetableEntryStatus status) {
    return status.name;
  }

  @override
  void openEntry(BuildContext context, TimetableEntry entry) {
    opened.add(entry.id);
  }
}

TimetableEntry entry(
  String id,
  DateTime start,
  DateTime end, {
  TimetableEntryStatus status = TimetableEntryStatus.scheduled,
  String code = 'CS302',
}) {
  return TimetableEntry(
    id: id,
    courseCode: code,
    courseName: 'Course $id',
    room: 'Room $id',
    start: start,
    end: end,
    status: status,
  );
}
