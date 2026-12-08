import 'package:flutter/foundation.dart';
import 'package:timetable_view_core/timetable_view_core.dart';

/// Where an entry goes in its day column: lecture that overlap share the
/// width of the column, side by side, each in its own [lane].
@immutable
class GridPlacement {
  const GridPlacement({
    required this.entry,
    required this.lane,
    required this.lanes,
  });

  final TimetableEntry entry;

  /// Index of the lane of [entry], from 0 (left).
  final int lane;

  /// Number of lanes of the group of overlapping entries [entry] is in.
  final int lanes;
}

/// Places the [entries] of one day in lanes.
///
/// Entries that overlap, directly or through others, form a group whose
/// lanes share the width of the column. Each entry takes the first lane free
/// at its start, so a lane is reused as soon as possible. An entry that ends
/// when another starts does not overlap it.
List<GridPlacement> placeEntries(List<TimetableEntry> entries) {
  final sorted = [...entries]
    ..sort((a, b) {
      final byStart = a.start.compareTo(b.start);
      return byStart != 0 ? byStart : b.end.compareTo(a.end);
    });

  final placements = <GridPlacement>[];
  var group = <(TimetableEntry, int)>[];
  var laneEnds = <DateTime>[];
  DateTime? groupEnd;

  void closeGroup() {
    for (final (entry, lane) in group) {
      placements.add(
        GridPlacement(entry: entry, lane: lane, lanes: laneEnds.length),
      );
    }
    group = [];
    laneEnds = [];
    groupEnd = null;
  }

  for (final entry in sorted) {
    final end = groupEnd;
    if (end != null && !entry.start.isBefore(end)) closeGroup();

    var lane = laneEnds.indexWhere((laneEnd) => !laneEnd.isAfter(entry.start));
    if (lane == -1) {
      lane = laneEnds.length;
      laneEnds.add(entry.end);
    } else {
      laneEnds[lane] = entry.end;
    }
    group.add((entry, lane));

    final currentEnd = groupEnd;
    if (currentEnd == null || entry.end.isAfter(currentEnd)) {
      groupEnd = entry.end;
    }
  }
  closeGroup();
  return placements;
}
