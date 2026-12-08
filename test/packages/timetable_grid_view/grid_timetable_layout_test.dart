import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timetable_grid_view/timetable_grid_view.dart';
import 'package:timetable_view_core/timetable_view_core.dart';

import '../helpers/fake_layout_delegate.dart';

void main() {
  const layout = GridTimetableLayout();
  final monday = DateTime(2026, 11, 30);
  final nextMonday = DateTime(2026, 12, 7);
  final wednesday = DateTime(2026, 12, 2);

  DateTime wed(int hour, [int minute = 0]) =>
      DateTime(2026, 12, 2, hour, minute);

  TimetableLayoutData week(List<TimetableEntry> entries) {
    return TimetableLayoutData(
      period: TimetablePeriod.week,
      start: monday,
      end: nextMonday,
      today: wednesday,
      entries: entries,
    );
  }

  TimetableLayoutData day(List<TimetableEntry> entries) {
    return TimetableLayoutData(
      period: TimetablePeriod.day,
      start: wednesday,
      end: DateTime(2026, 12, 3),
      today: wednesday,
      entries: entries,
    );
  }

  Future<void> pump(
    WidgetTester tester,
    TimetableLayoutData data,
    FakeLayoutDelegate delegate, {
    Locale locale = const Locale('en'),
  }) {
    return tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('hr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: Builder(
            builder: (context) => layout.build(context, data, delegate),
          ),
        ),
      ),
    );
  }

  test('is the grid view, in English and Croatian', () {
    expect(layout.id, 'grid');
    expect(layout.label.resolve(const Locale('en')), 'Grid');
    expect(layout.label.resolve(const Locale('hr')), 'Mreža');
  });

  group('columns', () {
    test('a day has one column', () {
      expect(layout.columnsOf(day(const [])), [wednesday]);
    });

    test('a week shows Monday to Friday', () {
      final columns = layout.columnsOf(week([entry('a', wed(9), wed(10))]));

      expect(columns, hasLength(5));
      expect(columns.first, monday);
      expect(columns.last.weekday, DateTime.friday);
    });

    test('a week shows the weekend when it has lectures', () {
      final columns = layout.columnsOf(
        week([
          entry('a', DateTime(2026, 12, 5, 10), DateTime(2026, 12, 5, 12)),
        ]),
      );

      expect(columns, hasLength(7));
      expect(columns.last.weekday, DateTime.sunday);
    });
  });

  group('hours', () {
    test('8:00 to 18:00 by default', () {
      expect(layout.hoursOf(day([entry('a', wed(9), wed(10))])), (8, 18));
    });

    test('extended to show early and late lectures', () {
      expect(
        layout.hoursOf(
          day([
            entry('a', wed(7, 30), wed(9)),
            entry('b', wed(18), wed(19, 15)),
          ]),
        ),
        (7, 20),
      );
    });

    test('a lecture ending at midnight ends the grid at 24:00', () {
      expect(
        layout.hoursOf(day([entry('a', wed(22), DateTime(2026, 12, 3))])),
        (8, 24),
      );
    });
  });

  testWidgets('a week has a heading for each weekday', (tester) async {
    await pump(
      tester,
      week([entry('a', wed(9), wed(10))]),
      FakeLayoutDelegate(),
    );

    for (final name in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('Sat'), findsNothing);
    expect(find.bySemanticsLabel('day 12-2'), findsOneWidget);
  });

  testWidgets('weekday headings follow the language', (tester) async {
    await pump(
      tester,
      week([entry('a', wed(9), wed(10))]),
      FakeLayoutDelegate(),
      locale: const Locale('hr'),
    );

    expect(find.text('Mon'), findsNothing);
    expect(find.text('pon'), findsOneWidget);
  });

  testWidgets('a day has no weekday headings, and room for the name', (
    tester,
  ) async {
    await pump(
      tester,
      day([entry('a', wed(9), wed(10))]),
      FakeLayoutDelegate(),
    );

    expect(find.text('Wed'), findsNothing);
    expect(find.text('CS302'), findsOneWidget);
    expect(find.text('Course a'), findsOneWidget);
    expect(find.text('Room a'), findsOneWidget);
  });

  testWidgets('a lecture is placed at its time', (tester) async {
    await pump(
      tester,
      day([entry('a', wed(10), wed(11, 30))]),
      FakeLayoutDelegate(),
    );

    final tile = tester.getRect(find.byKey(const ValueKey('grid-entry-a')));
    final grid = tester.getRect(find.byType(SingleChildScrollView));
    expect(tile.top - grid.top, layout.hourHeight * 2);
    expect(tile.height, layout.hourHeight * 1.5);
  });

  testWidgets('overlapping lectures are side by side', (tester) async {
    await pump(
      tester,
      day([entry('a', wed(9), wed(10, 30)), entry('b', wed(9), wed(10))]),
      FakeLayoutDelegate(),
    );

    final a = tester.getRect(find.byKey(const ValueKey('grid-entry-a')));
    final b = tester.getRect(find.byKey(const ValueKey('grid-entry-b')));
    expect(a.top, b.top);
    expect(a.overlaps(b), isFalse);
    expect(a.width, closeTo(b.width, 0.01));
  });

  testWidgets('cancelled and moved lectures stand out with theme colours', (
    tester,
  ) async {
    await pump(
      tester,
      day([
        entry('a', wed(9), wed(10), status: TimetableEntryStatus.cancelled),
        entry('b', wed(11), wed(12), status: TimetableEntryStatus.moved),
        entry('c', wed(13), wed(14)),
      ]),
      FakeLayoutDelegate(),
    );
    final colors = Theme.of(tester.element(find.byType(Scaffold))).colorScheme;

    Color colorOf(String id) => tester
        .widget<Material>(
          find.descendant(
            of: find.byKey(ValueKey('grid-entry-$id')),
            matching: find.byType(Material),
          ),
        )
        .color!;

    expect(colorOf('a'), colors.errorContainer);
    expect(colorOf('b'), colors.tertiaryContainer);
    expect(colorOf('c'), colors.primaryContainer);
    expect(find.byIcon(Icons.event_busy_outlined), findsOneWidget);
    expect(find.byIcon(Icons.update), findsOneWidget);

    final code = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('grid-entry-a')),
        matching: find.text('CS302'),
      ),
    );
    expect(code.style?.decoration, TextDecoration.lineThrough);
    expect(
      find.bySemanticsLabel(RegExp(r'Course a, .*, Room a, cancelled')),
      findsOneWidget,
    );
  });

  testWidgets('tapping a lecture opens its details', (tester) async {
    final delegate = FakeLayoutDelegate();
    await pump(tester, week([entry('a', wed(9), wed(10))]), delegate);

    await tester.tap(find.byKey(const ValueKey('grid-entry-a')));

    expect(delegate.opened, ['a']);
  });

  testWidgets('shows the banner of the app above the grid', (tester) async {
    await pump(
      tester,
      day([entry('a', wed(9), wed(10))]),
      FakeLayoutDelegate(banner: const Text('banner')),
    );

    expect(
      tester.getBottomLeft(find.text('banner')).dy,
      lessThanOrEqualTo(
        tester.getTopLeft(find.byType(SingleChildScrollView)).dy,
      ),
    );
  });

  testWidgets('a short lecture never overflows its tile', (tester) async {
    await pump(
      tester,
      week([entry('a', wed(9), wed(9, 15))]),
      FakeLayoutDelegate(),
    );

    expect(tester.takeException(), isNull);
  });

  group('hour labels are never cut', () {
    Iterable<RenderParagraph> hourLabels(WidgetTester tester) {
      return tester
          .renderObjectList<RenderParagraph>(
            find.textContaining(RegExp(r'^\d{1,2}:00')),
          )
          .where((paragraph) => paragraph.maxLines == 1);
    }

    for (final (name, data) in [
      ('in a day', day([entry('a', wed(9), wed(13))])),
      ('in a week', week([entry('a', wed(9), wed(13))])),
    ]) {
      testWidgets('with AM and PM, $name', (tester) async {
        await pump(tester, data, FakeLayoutDelegate());

        final labels = hourLabels(tester).toList();
        expect(
          labels.map((label) => label.text.toPlainText()),
          containsAll(['10:00 AM', '12:00 PM']),
        );
        for (final label in labels) {
          expect(
            label.didExceedMaxLines,
            isFalse,
            reason: '"${label.text.toPlainText()}" is cut',
          );
        }
      });
    }

    testWidgets('with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(
        tester,
        week([entry('a', wed(9), wed(13))]),
        FakeLayoutDelegate(),
      );

      for (final label in hourLabels(tester)) {
        expect(label.didExceedMaxLines, isFalse);
      }
    });
  });

  testWidgets('can always be pulled to refresh', (tester) async {
    await pump(
      tester,
      day([entry('a', wed(9), wed(10))]),
      FakeLayoutDelegate(),
    );

    final scroll = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    expect(scroll.physics, isA<AlwaysScrollableScrollPhysics>());
  });
}
