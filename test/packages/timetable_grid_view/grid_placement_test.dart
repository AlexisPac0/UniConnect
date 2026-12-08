import 'package:flutter_test/flutter_test.dart';
import 'package:timetable_grid_view/timetable_grid_view.dart';

import '../helpers/fake_layout_delegate.dart';

DateTime _at(int hour, [int minute = 0]) => DateTime(2026, 12, 2, hour, minute);

void main() {
  Map<String, (int, int)> lanesOf(List<GridPlacement> placements) {
    return {for (final p in placements) p.entry.id: (p.lane, p.lanes)};
  }

  test('entries that do not overlap each take the full width', () {
    final placements = placeEntries([
      entry('a', _at(9), _at(10)),
      entry('b', _at(10), _at(11)),
    ]);

    expect(lanesOf(placements), {'a': (0, 1), 'b': (0, 1)});
  });

  test('overlapping entries are side by side', () {
    final placements = placeEntries([
      entry('b', _at(9, 30), _at(11)),
      entry('a', _at(9), _at(10)),
    ]);

    expect(lanesOf(placements), {'a': (0, 2), 'b': (1, 2)});
  });

  test('a lane is reused once free, within the same group', () {
    final placements = placeEntries([
      entry('a', _at(9), _at(10)),
      entry('b', _at(9), _at(12)),
      entry('c', _at(10), _at(11)),
    ]);

    expect(lanesOf(placements), {'a': (1, 2), 'b': (0, 2), 'c': (1, 2)});
  });

  test('three entries at the same time get three lanes', () {
    final placements = placeEntries([
      entry('a', _at(9), _at(10)),
      entry('b', _at(9), _at(10)),
      entry('c', _at(9), _at(10)),
    ]);

    expect(placements.map((p) => p.lanes).toSet(), {3});
    expect(placements.map((p) => p.lane).toSet(), {0, 1, 2});
  });

  test('a later group starts again with one lane', () {
    final placements = placeEntries([
      entry('a', _at(9), _at(10)),
      entry('b', _at(9, 30), _at(10, 30)),
      entry('c', _at(14), _at(15)),
    ]);

    expect(lanesOf(placements)['c'], (0, 1));
  });

  test('no entries, no placements', () {
    expect(placeEntries(const []), isEmpty);
  });
}
