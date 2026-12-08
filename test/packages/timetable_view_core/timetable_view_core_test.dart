import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timetable_view_core/timetable_view_core.dart';

class _FakeLayout implements TimetableLayout {
  const _FakeLayout(this.id);

  @override
  final String id;

  @override
  IconData get icon => Icons.circle;

  @override
  TimetableLayoutLabel get label =>
      const TimetableLayoutLabel(en: 'Fake', hr: 'Lažni');

  @override
  Widget build(
    BuildContext context,
    TimetableLayoutData data,
    TimetableLayoutDelegate delegate,
  ) => const SizedBox();
}

TimetableEntry _entry(String id, DateTime start, DateTime end) {
  return TimetableEntry(
    id: id,
    courseCode: 'CS302',
    courseName: 'Mobile Application Development',
    room: 'Lab B2',
    start: start,
    end: end,
  );
}

void main() {
  final monday = DateTime(2026, 11, 30);
  final sunday = DateTime(2026, 12, 6);
  final nextMonday = DateTime(2026, 12, 7);

  group('TimetableEntry', () {
    test('overlaps another entry sharing some time, not a touching one', () {
      final nine = _entry(
        'a',
        DateTime(2026, 12, 2, 9),
        DateTime(2026, 12, 2, 10),
      );
      final half = _entry(
        'b',
        DateTime(2026, 12, 2, 9, 30),
        DateTime(2026, 12, 2, 11),
      );
      final ten = _entry(
        'c',
        DateTime(2026, 12, 2, 10),
        DateTime(2026, 12, 2, 11),
      );

      expect(nine.overlaps(half), isTrue);
      expect(half.overlaps(nine), isTrue);
      expect(nine.overlaps(ten), isFalse);
    });

    test('knows its day and status', () {
      final entry = TimetableEntry(
        id: 'a',
        courseCode: 'CS302',
        courseName: 'Mobile',
        room: 'B2',
        start: DateTime(2026, 12, 2, 9),
        end: DateTime(2026, 12, 2, 10),
        status: TimetableEntryStatus.cancelled,
      );

      expect(entry.day, DateTime(2026, 12, 2));
      expect(entry.isCancelled, isTrue);
      expect(entry.isMoved, isFalse);
    });

    test('compares by value', () {
      final a = _entry(
        'a',
        DateTime(2026, 12, 2, 9),
        DateTime(2026, 12, 2, 10),
      );
      final b = _entry(
        'a',
        DateTime(2026, 12, 2, 9),
        DateTime(2026, 12, 2, 10),
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });

  group('TimetableLayoutData', () {
    final friday = _entry(
      'fri',
      DateTime(2026, 12, 4, 9),
      DateTime(2026, 12, 4, 10),
    );
    final wednesdayLate = _entry(
      'wed2',
      DateTime(2026, 12, 2, 13),
      DateTime(2026, 12, 2, 14),
    );
    final wednesday = _entry(
      'wed1',
      DateTime(2026, 12, 2, 9),
      DateTime(2026, 12, 2, 10),
    );

    final data = TimetableLayoutData(
      period: TimetablePeriod.week,
      start: monday,
      end: nextMonday,
      today: DateTime(2026, 12, 2),
      entries: [friday, wednesdayLate, wednesday],
    );

    test('sorts the entries by start time', () {
      expect(data.entries.map((e) => e.id), ['wed1', 'wed2', 'fri']);
    });

    test('lists every day of the period, end excluded', () {
      expect(data.daysInPeriod, hasLength(7));
      expect(data.daysInPeriod.first, monday);
      expect(data.daysInPeriod.last, sunday);
    });

    test('keeps days on midnight across a daylight saving change', () {
      final october = TimetableLayoutData(
        period: TimetablePeriod.week,
        start: DateTime(2026, 10, 19),
        end: DateTime(2026, 10, 26),
        today: DateTime(2026, 10, 19),
        entries: const [],
      );

      expect(october.daysInPeriod, hasLength(7));
      expect(october.daysInPeriod.every((day) => day.hour == 0), isTrue);
    });

    test('groups the entries by day', () {
      final days = data.days;

      expect(days.map((d) => d.day), [
        DateTime(2026, 12, 2),
        DateTime(2026, 12, 4),
      ]);
      expect(days.first.entries.map((e) => e.id), ['wed1', 'wed2']);
      expect(data.entriesOn(DateTime(2026, 12, 4, 15)), [friday]);
      expect(data.entriesOn(monday), isEmpty);
    });

    test('recognises today', () {
      expect(data.isToday(DateTime(2026, 12, 2, 18)), isTrue);
      expect(data.isToday(monday), isFalse);
    });
  });

  group('TimetableLayouts', () {
    test('the first view is the default one', () {
      final layouts = TimetableLayouts(const [
        _FakeLayout('list'),
        _FakeLayout('grid'),
      ]);

      expect(layouts.defaultLayout.id, 'list');
      expect(layouts.byId('grid').id, 'grid');
    });

    test('falls back to the default view for an unknown id', () {
      final layouts = TimetableLayouts(const [_FakeLayout('list')]);

      expect(layouts.byId('calendar').id, 'list');
      expect(layouts.byId(null).id, 'list');
    });

    test('needs at least one view, each with its own id', () {
      expect(() => TimetableLayouts(const []), throwsArgumentError);
      expect(
        () =>
            TimetableLayouts(const [_FakeLayout('list'), _FakeLayout('list')]),
        throwsArgumentError,
      );
    });
  });

  test('a label is in Croatian for hr and in English otherwise', () {
    const label = TimetableLayoutLabel(en: 'Grid', hr: 'Mreža');

    expect(label.resolve(const Locale('hr')), 'Mreža');
    expect(label.resolve(const Locale('en')), 'Grid');
    expect(label.resolve(const Locale('de')), 'Grid');
  });
}
