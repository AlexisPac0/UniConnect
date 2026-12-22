import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/session/app_session.dart';
import 'package:uniconnect/core/session/user_role.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_entry.dart';
import 'package:uniconnect/features/attendance/domain/entities/live_attendance.dart';
import 'package:uniconnect/features/attendance/domain/usecases/correct_attendance.dart';
import 'package:uniconnect/features/attendance/domain/usecases/watch_live_attendance.dart';
import 'package:uniconnect/features/attendance/presentation/cubit/live_attendance_cubit.dart';

import '../../fixtures.dart';

class MockWatchLiveAttendance extends Mock implements WatchLiveAttendance {}

class MockCorrectAttendance extends Mock implements CorrectAttendance {}

void main() {
  late MockWatchLiveAttendance watch;
  late MockCorrectAttendance correct;
  late AppSession session;
  late StreamController<Result<LiveAttendance>> source;
  late LiveAttendanceCubit cubit;

  setUp(() {
    watch = MockWatchLiveAttendance();
    correct = MockCorrectAttendance();
    session = AppSession(
      const SessionSignedIn(
        userId: tProfessorId,
        role: UserRole.professor,
        displayName: 'Marko Martin',
      ),
    );
    when(() => watch(tOpenSession)).thenAnswer((_) {
      source = StreamController();
      return source.stream;
    });
    cubit = LiveAttendanceCubit(
      watchLiveAttendance: watch,
      correctAttendance: correct,
      session: session,
      attendanceSession: tOpenSession,
      offlineDelay: const Duration(milliseconds: 20),
    )..watch();
  });

  tearDown(() => cubit.close());

  Future<void> receive(
    List<AttendanceEntry> entries, {
    bool fromCache = false,
  }) {
    source.add(
      Success(LiveAttendance(entries: entries, isFromCache: fromCache)),
    );
    return pumpEventQueue();
  }

  LiveAttendanceLoaded loaded() => cubit.state as LiveAttendanceLoaded;

  Future<void> delay() => Future.delayed(const Duration(milliseconds: 60));

  CorrectAttendanceParams params(
    AttendanceEntry entry, {
    required bool isPresent,
  }) => CorrectAttendanceParams(
    session: tOpenSession,
    entry: entry,
    isPresent: isPresent,
    professorId: tProfessorId,
  );

  test('a check-in appears without any action', () async {
    expect(cubit.state, const LiveAttendanceLoading());

    await receive([tNoCheckIn]);
    expect(loaded().attendance.presentCount, 0);

    await receive([tNoCheckIn, tCheckedIn]);
    expect(loaded().attendance.entries, [tNoCheckIn, tCheckedIn]);
    expect(loaded().attendance.presentCount, 1);
  });

  test('stops listening when the screen is closed', () async {
    expect(source.hasListener, isTrue);

    await cubit.close();

    expect(source.hasListener, isFalse);
  });

  test('shows a failure, then listens again on retry', () async {
    source.add(const Failure(PermissionFailure()));
    await pumpEventQueue();
    expect(cubit.state, const LiveAttendanceLoadFailure(PermissionFailure()));

    cubit.watch();
    await receive([tCheckedIn]);

    expect(loaded().attendance.entries, [tCheckedIn]);
  });

  group('connection', () {
    test('lost, then back', () async {
      await receive([tCheckedIn]);
      await receive([tCheckedIn], fromCache: true);
      expect(loaded().isOffline, isFalse);
      await delay();
      expect(loaded().isOffline, isTrue);

      await receive([tCheckedIn]);
      expect(loaded().isOffline, isFalse);
    });

    test('a cached list confirmed at once is not offline', () async {
      await receive([tCheckedIn], fromCache: true);
      await receive([tCheckedIn]);
      await delay();

      expect(loaded().isOffline, isFalse);
    });

    test('an empty cache keeps loading until known to be offline', () async {
      await receive([], fromCache: true);
      expect(cubit.state, const LiveAttendanceLoading());

      await delay();
      expect(loaded().isOffline, isTrue);
    });
  });

  group('correct', () {
    for (final (name, entry, isPresent) in [
      ('present to absent', tCheckedIn, false),
      ('absent to present', tCorrected, true),
      ('no check-in to present', tNoCheckIn, true),
    ]) {
      test('$name: saves, then shows what the backend sends', () async {
        final saved = Completer<Result<void>>();
        when(
          () => correct(params(entry, isPresent: isPresent)),
        ).thenAnswer((_) => saved.future);
        await receive([entry]);

        final done = cubit.correct(entry, isPresent: isPresent);
        expect(loaded().savingStudentIds, {entry.studentId});
        expect(loaded().attendance.entries, [entry]);
        // Ignored: already saving.
        await cubit.correct(entry, isPresent: isPresent);

        saved.complete(const Success(null));
        await done;

        expect(loaded().savingStudentIds, isEmpty);
        expect(loaded().failure, isNull);
        verify(() => correct(params(entry, isPresent: isPresent))).called(1);
      });
    }

    test('a failure keeps the recorded state', () async {
      when(
        () => correct(params(tCheckedIn, isPresent: false)),
      ).thenAnswer((_) async => const Failure(NetworkFailure()));
      await receive([tCheckedIn]);

      await cubit.correct(tCheckedIn, isPresent: false);

      expect(loaded().attendance.entries, [tCheckedIn]);
      expect(loaded().savingStudentIds, isEmpty);
      expect(loaded().failure, const NetworkFailure());
    });

    test('needs a signed-in user', () async {
      await receive([tCheckedIn]);
      session.setSignedOut();

      await cubit.correct(tCheckedIn, isPresent: false);

      expect(loaded().failure, const SignedOutFailure());
      verifyZeroInteractions(correct);
    });
  });
}
