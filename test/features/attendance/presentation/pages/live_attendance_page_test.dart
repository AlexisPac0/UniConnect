import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_entry.dart';
import 'package:uniconnect/features/attendance/domain/entities/live_attendance.dart';
import 'package:uniconnect/features/attendance/presentation/cubit/live_attendance_cubit.dart';
import 'package:uniconnect/features/attendance/presentation/pages/live_attendance_page.dart';

import '../../../../helpers/pump_themed.dart';
import '../../fixtures.dart';

class MockLiveAttendanceCubit extends MockCubit<LiveAttendanceState>
    implements LiveAttendanceCubit {}

void main() {
  late MockLiveAttendanceCubit cubit;

  setUpAll(() => registerFallbackValue(tNoCheckIn));

  setUp(() {
    cubit = MockLiveAttendanceCubit();
    when(
      () => cubit.correct(any(), isPresent: any(named: 'isPresent')),
    ).thenAnswer((_) async {});
  });

  Future<void> pumpView(WidgetTester tester, LiveAttendanceState state) {
    when(() => cubit.state).thenReturn(state);
    return pumpThemed(
      tester,
      BlocProvider<LiveAttendanceCubit>.value(
        value: cubit,
        child: const LiveAttendanceView(),
      ),
    );
  }

  LiveAttendanceLoaded loadedWith(
    List<AttendanceEntry> entries, {
    bool isOffline = false,
    Set<String> saving = const {},
  }) => LiveAttendanceLoaded(
    attendance: LiveAttendance(entries: entries),
    isOffline: isOffline,
    savingStudentIds: saving,
  );

  testWidgets('shows a loader while loading', (tester) async {
    await pumpView(tester, const LiveAttendanceLoading());

    expect(find.byType(AppLoader), findsOneWidget);
  });

  testWidgets('shows the load error and retries', (tester) async {
    await pumpView(tester, const LiveAttendanceLoadFailure(NetworkFailure()));

    await tester.tap(find.text('Retry'));

    verify(cubit.watch).called(1);
  });

  testWidgets('explains an empty list', (tester) async {
    await pumpView(tester, loadedWith([]));

    expect(find.text('No students'), findsOneWidget);
  });

  testWidgets('shows names, statuses, times and the count', (tester) async {
    await pumpView(tester, loadedWith([tNoCheckIn, tCheckedIn]));

    expect(find.text('1 of 2 present'), findsOneWidget);
    expect(find.text('Ana Anic'), findsOneWidget);
    expect(find.text('Not checked in'), findsOneWidget);
    expect(find.text('Ivan Ivic'), findsOneWidget);
    expect(
      find.text('Status: present · Checked in at 9:12 AM'),
      findsOneWidget,
    );
    expect(find.textContaining('Manually corrected'), findsNothing);
  });

  testWidgets('flags a correction with an icon and a text', (tester) async {
    await pumpView(tester, loadedWith([tCorrected]));

    expect(find.byIcon(Icons.edit_note), findsOneWidget);
    expect(find.text('Manually corrected at 9:40 AM'), findsOneWidget);
    expect(
      find.text('Status: absent · Checked in at 9:12 AM'),
      findsOneWidget,
      reason: 'the original check-in is still shown',
    );
  });

  for (final (name, entry, label, isPresent) in [
    ('present to absent', tCheckedIn, 'Absent', false),
    ('absent to present', tCorrected, 'Present', true),
    ('no check-in to present', tNoCheckIn, 'Present', true),
    ('no check-in to absent', tNoCheckIn, 'Absent', false),
  ]) {
    testWidgets('corrects $name', (tester) async {
      await pumpView(tester, loadedWith([entry]));

      await tester.tap(find.text(label));

      verify(() => cubit.correct(entry, isPresent: isPresent)).called(1);
    });
  }

  testWidgets('tapping the current status corrects nothing', (tester) async {
    await pumpView(tester, loadedWith([tCheckedIn]));

    await tester.tap(find.text('Present'));

    verifyNever(() => cubit.correct(any(), isPresent: any(named: 'isPresent')));
  });

  testWidgets('disables the choice while saving', (tester) async {
    await pumpView(tester, loadedWith([tCheckedIn], saving: {'ivan'}));

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tester.tap(find.text('Absent'));

    verifyNever(() => cubit.correct(any(), isPresent: any(named: 'isPresent')));
  });

  testWidgets('a failed correction shows the error and the real status', (
    tester,
  ) async {
    final initial = loadedWith([tCheckedIn]);
    whenListen(
      cubit,
      Stream.value(initial.copyWith(failure: const UnexpectedFailure())),
      initialState: initial,
    );
    await pumpThemed(
      tester,
      BlocProvider<LiveAttendanceCubit>.value(
        value: cubit,
        child: const LiveAttendanceView(),
      ),
    );
    await tester.pump();

    expect(
      find.text('Could not save the correction. Please try again.'),
      findsOneWidget,
    );
    expect(find.textContaining('Status: present'), findsOneWidget);
  });

  testWidgets('tells when the connection is lost', (tester) async {
    await pumpView(tester, loadedWith([tCheckedIn], isOffline: true));

    expect(
      find.text('Offline – this list may be out of date.'),
      findsOneWidget,
    );
    expect(find.text('Ivan Ivic'), findsOneWidget);
  });
}
