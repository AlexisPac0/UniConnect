import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timetable_list_view/timetable_list_view.dart';
import 'package:timetable_view_core/timetable_view_core.dart';

import '../helpers/fake_layout_delegate.dart';

void main() {
  const layout = ListTimetableLayout();
  final monday = DateTime(2026, 11, 30);
  final wednesday = DateTime(2026, 12, 2);

  final wednesdayLecture = entry(
    'a',
    DateTime(2026, 12, 2, 9),
    DateTime(2026, 12, 2, 10),
  );
  final fridayLecture = entry(
    'b',
    DateTime(2026, 12, 4, 9),
    DateTime(2026, 12, 4, 10),
  );

  Future<void> pump(
    WidgetTester tester,
    TimetableLayoutData data,
    FakeLayoutDelegate delegate,
  ) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => layout.build(context, data, delegate),
          ),
        ),
      ),
    );
  }

  test('is the list view, in English and Croatian', () {
    expect(layout.id, 'list');
    expect(layout.label.resolve(const Locale('en')), 'List');
    expect(layout.label.resolve(const Locale('hr')), 'Popis');
  });

  testWidgets('a day lists the cards of the app, with the banner first', (
    tester,
  ) async {
    await pump(
      tester,
      TimetableLayoutData(
        period: TimetablePeriod.day,
        start: wednesday,
        end: DateTime(2026, 12, 3),
        today: wednesday,
        entries: [wednesdayLecture],
      ),
      FakeLayoutDelegate(banner: const Text('banner')),
    );

    expect(find.text('card a'), findsOneWidget);
    expect(find.textContaining('day '), findsNothing);
    expect(
      tester.getTopLeft(find.text('banner')).dy,
      lessThan(tester.getTopLeft(find.text('card a')).dy),
    );
  });

  testWidgets('a week groups the cards under a heading for each day', (
    tester,
  ) async {
    await pump(
      tester,
      TimetableLayoutData(
        period: TimetablePeriod.week,
        start: monday,
        end: DateTime(2026, 12, 7),
        today: wednesday,
        entries: [fridayLecture, wednesdayLecture],
      ),
      FakeLayoutDelegate(),
    );

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(find.text('day 12-2'), findsOneWidget);
    expect(find.text('day 12-4'), findsOneWidget);
    expect(top('day 12-2'), lessThan(top('card a')));
    expect(top('card a'), lessThan(top('day 12-4')));
    expect(top('day 12-4'), lessThan(top('card b')));
  });

  testWidgets('can always be pulled, even when short', (tester) async {
    await pump(
      tester,
      TimetableLayoutData(
        period: TimetablePeriod.day,
        start: wednesday,
        end: DateTime(2026, 12, 3),
        today: wednesday,
        entries: [wednesdayLecture],
      ),
      FakeLayoutDelegate(),
    );

    final list = tester.widget<ListView>(find.byType(ListView));
    expect(list.physics, isA<AlwaysScrollableScrollPhysics>());
  });
}
