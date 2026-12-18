import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/features/timetable/domain/entities/date_range.dart';

void main() {
  test('the end must be after the start', () {
    final moment = DateTime(2026, 12, 2);

    expect(() => DateRange(moment, moment), throwsArgumentError);
    expect(
      () => DateRange(moment, moment.subtract(const Duration(hours: 1))),
      throwsArgumentError,
    );
  });

  test('contains includes the start and excludes the end', () {
    final range = DateRange(DateTime(2026, 12, 2), DateTime(2026, 12, 3));

    expect(range.contains(DateTime(2026, 12, 2)), isTrue);
    expect(range.contains(DateTime(2026, 12, 2, 23, 59)), isTrue);
    expect(range.contains(DateTime(2026, 12, 3)), isFalse);
    expect(range.contains(DateTime(2026, 12, 1, 23, 59)), isFalse);
  });

  group('day', () {
    test('runs from midnight to the next midnight', () {
      expect(
        DateRange.day(DateTime(2026, 12, 2, 15, 30)),
        DateRange(DateTime(2026, 12, 2), DateTime(2026, 12, 3)),
      );
    });

    test('crosses months and years', () {
      expect(
        DateRange.day(DateTime(2026, 12, 31, 8)).end,
        DateTime(2027, 1, 1),
      );
    });

    test('stays on midnight on a daylight saving time change', () {
      // In Europe, 29 March 2026 is 23 hours long.
      final range = DateRange.day(DateTime(2026, 3, 29, 12));

      expect(range.start, DateTime(2026, 3, 29));
      expect(range.end, DateTime(2026, 3, 30));
    });
  });

  group('week', () {
    final week = DateRange(DateTime(2026, 11, 30), DateTime(2026, 12, 7));

    test('runs from Monday to the next Monday', () {
      expect(DateRange.week(DateTime(2026, 12, 2, 15)), week);
    });

    test('a Monday and a Sunday belong to the same week', () {
      expect(DateRange.week(DateTime(2026, 11, 30)), week);
      expect(DateRange.week(DateTime(2026, 12, 6, 23, 59)), week);
    });

    test('crosses months and years', () {
      expect(
        DateRange.week(DateTime(2027, 1, 1)),
        DateRange(DateTime(2026, 12, 28), DateTime(2027, 1, 4)),
      );
    });
  });

  test('days lists the midnight of each day, the end excluded', () {
    expect(DateRange.day(DateTime(2026, 12, 2, 8)).days, [
      DateTime(2026, 12, 2),
    ]);
    // The clocks go back on Sunday 25 October 2026 in Croatia.
    expect(DateRange.week(DateTime(2026, 10, 25)).days, [
      for (var day = 19; day <= 25; day++) DateTime(2026, 10, day),
    ]);
  });
}
