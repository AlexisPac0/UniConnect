import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/session/app_session.dart';
import 'package:uniconnect/core/session/user_role.dart';
import 'package:uniconnect/features/attendance/domain/failures/attendance_failures.dart';
import 'package:uniconnect/features/attendance/domain/usecases/close_attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/usecases/get_attendance_session_secret.dart';
import 'package:uniconnect/features/attendance/domain/usecases/open_attendance_session.dart';
import 'package:uniconnect/features/attendance/presentation/cubit/attendance_session_cubit.dart';
import 'package:uniconnect/features/attendance/presentation/pages/attendance_session_page.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_professor_lectures.dart';

import '../../../../helpers/pump_themed.dart';
import '../../fixtures.dart';

class MockGetProfessorLectures extends Mock implements GetProfessorLectures {}

class MockOpenAttendanceSession extends Mock implements OpenAttendanceSession {}

class MockCloseAttendanceSession extends Mock
    implements CloseAttendanceSession {}

class MockGetAttendanceSessionSecret extends Mock
    implements GetAttendanceSessionSecret {}

Lecture lectureAt(
  String id,
  DateTime start, {
  LectureStatus status = LectureStatus.scheduled,
}) {
  return Lecture(
    id: id,
    courseId: 'c1',
    courseCode: 'CS302',
    courseName: 'Mobile Application Development',
    professorId: tProfessorId,
    professorName: 'Marko Martin',
    room: 'Lab B2',
    startTime: start,
    endTime: start.add(const Duration(minutes: 90)),
    status: status,
  );
}

void main() {
  late MockGetProfessorLectures getProfessorLectures;
  late MockOpenAttendanceSession openAttendanceSession;
  late MockCloseAttendanceSession closeAttendanceSession;
  late AppSession session;
  late MockGetAttendanceSessionSecret getAttendanceSessionSecret;

  final tParams = OpenAttendanceSessionParams(
    lecture: tLecture,
    professorId: tProfessorId,
  );

  setUpAll(() {
    registerFallbackValue(tParams);
    registerFallbackValue(tOpenSession);
  });

  setUp(() {
    getProfessorLectures = MockGetProfessorLectures();
    openAttendanceSession = MockOpenAttendanceSession();
    closeAttendanceSession = MockCloseAttendanceSession();
    getAttendanceSessionSecret = MockGetAttendanceSessionSecret();
    when(() => getAttendanceSessionSecret(tOpenSession.id)).thenAnswer(
      (_) async => Success(base64UrlEncode(List<int>.filled(32, 7))),
    );
    session = AppSession(
      const SessionSignedIn(
        userId: tProfessorId,
        role: UserRole.professor,
        displayName: 'Marko Martin',
      ),
    );
  });

  AttendanceSessionCubit buildCubit({DateTime Function()? now}) {
    return AttendanceSessionCubit(
      getProfessorLectures: getProfessorLectures,
      openAttendanceSession: openAttendanceSession,
      closeAttendanceSession: closeAttendanceSession,
      getAttendanceSessionSecret: getAttendanceSessionSecret,
      session: session,
      now: now ?? () => tNow,
    );
  }

  test('starts by loading', () {
    expect(buildCubit().state, const AttendanceSessionLoading());
  });

  group('load', () {
    final yesterday = lectureAt('l0', DateTime(2026, 12, 16, 9));
    final cancelled = lectureAt(
      'l2',
      DateTime(2026, 12, 17, 14),
      status: LectureStatus.cancelled,
    );
    final tomorrow = lectureAt('l3', DateTime(2026, 12, 18, 9));

    blocTest<AttendanceSessionCubit, AttendanceSessionState>(
      "keeps only today's lectures that are not cancelled",
      setUp: () => when(() => getProfessorLectures(tProfessorId)).thenAnswer(
        (_) async => Success([yesterday, tLecture, cancelled, tomorrow]),
      ),
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        const AttendanceSessionLoading(),
        AttendanceSessionLectures(lectures: [tLecture]),
      ],
    );

    blocTest<AttendanceSessionCubit, AttendanceSessionState>(
      'emits a load failure',
      setUp: () => when(
        () => getProfessorLectures(tProfessorId),
      ).thenAnswer((_) async => const Failure(NetworkFailure())),
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => const [
        AttendanceSessionLoading(),
        AttendanceSessionLoadFailure(NetworkFailure()),
      ],
    );

    blocTest<AttendanceSessionCubit, AttendanceSessionState>(
      'fails without loading when nobody is signed in',
      setUp: () => session = AppSession(const SessionSignedOut()),
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => const [AttendanceSessionLoadFailure(SignedOutFailure())],
      verify: (_) => verifyNever(() => getProfessorLectures(any())),
    );
  });

  group('open', () {
    blocTest<AttendanceSessionCubit, AttendanceSessionState>(
      'opens the session of the lecture',
      setUp: () => when(
        () => openAttendanceSession(tParams),
      ).thenAnswer((_) async => Success(tOpenSession)),
      build: buildCubit,
      seed: () => AttendanceSessionLectures(lectures: [tLecture]),
      act: (cubit) => cubit.open(tLecture),
      expect: () => [
        AttendanceSessionLectures(lectures: [tLecture], opening: tLecture),
        AttendanceSessionOpen(
          session: tOpenSession,
          lecture: tLecture,
          isQrLoading: true,
        ),
        isA<AttendanceSessionOpen>()
            .having((state) => state.qrToken, 'QR token', isNotNull)
            .having((state) => state.qrSecondsRemaining, 'countdown', 10),
      ],
    );

    blocTest<AttendanceSessionCubit, AttendanceSessionState>(
      'shows why the session could not be opened',
      setUp: () => when(
        () => openAttendanceSession(tParams),
      ).thenAnswer((_) async => const Failure(CancelledLectureFailure())),
      build: buildCubit,
      seed: () => AttendanceSessionLectures(lectures: [tLecture]),
      act: (cubit) => cubit.open(tLecture),
      expect: () => [
        AttendanceSessionLectures(lectures: [tLecture], opening: tLecture),
        AttendanceSessionLectures(
          lectures: [tLecture],
          failure: const CancelledLectureFailure(),
        ),
      ],
    );

    blocTest<AttendanceSessionCubit, AttendanceSessionState>(
      'ignores a second tap while opening',
      build: buildCubit,
      seed: () =>
          AttendanceSessionLectures(lectures: [tLecture], opening: tLecture),
      act: (cubit) => cubit.open(tLecture),
      expect: () => const <AttendanceSessionState>[],
      verify: (_) => verifyNever(() => openAttendanceSession(any())),
    );
  });

  testWidgets('rotates the displayed QR and cancels the timer on dispose', (
    tester,
  ) async {
    var now = tNow;
    when(() => getProfessorLectures(tProfessorId)).thenAnswer(
      (_) async => Success([tLecture]),
    );
    when(() => openAttendanceSession(tParams)).thenAnswer(
      (_) async => Success(tOpenSession),
    );
    final cubit = buildCubit(now: () => now);
    await cubit.load();
    await cubit.open(tLecture);
    await pumpThemed(
      tester,
      BlocProvider<AttendanceSessionCubit>.value(
        value: cubit,
        child: const AttendanceSessionView(),
      ),
    );
    final first = tester.widget<QrImageView>(find.byType(QrImageView)).key;
    expect(find.text('New code in 10 s'), findsOneWidget);
    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('New code in 9 s'), findsOneWidget);
    now = now.add(const Duration(seconds: 9));
    await tester.pump(const Duration(seconds: 9));
    final second = tester.widget<QrImageView>(find.byType(QrImageView)).key;
    expect(second, isNot(first));
    expect(
      second,
      ValueKey<String>((cubit.state as AttendanceSessionOpen).qrToken!),
    );
    expect(find.text('New code in 10 s'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await cubit.close();
  });

  group('close', () {
    blocTest<AttendanceSessionCubit, AttendanceSessionState>(
      'closes the open session',
      setUp: () => when(
        () => closeAttendanceSession(tOpenSession),
      ).thenAnswer((_) async => Success(tClosedSession)),
      build: buildCubit,
      seed: () =>
          AttendanceSessionOpen(session: tOpenSession, lecture: tLecture),
      act: (cubit) => cubit.closeSession(),
      expect: () => [
        AttendanceSessionOpen(
          session: tOpenSession,
          lecture: tLecture,
          isClosing: true,
        ),
        AttendanceSessionClosed(session: tClosedSession, lecture: tLecture),
      ],
    );

    blocTest<AttendanceSessionCubit, AttendanceSessionState>(
      'keeps the session open when closing fails',
      setUp: () => when(
        () => closeAttendanceSession(tOpenSession),
      ).thenAnswer((_) async => const Failure(NetworkFailure())),
      build: buildCubit,
      seed: () =>
          AttendanceSessionOpen(session: tOpenSession, lecture: tLecture),
      act: (cubit) => cubit.closeSession(),
      expect: () => [
        AttendanceSessionOpen(
          session: tOpenSession,
          lecture: tLecture,
          isClosing: true,
        ),
        AttendanceSessionOpen(
          session: tOpenSession,
          lecture: tLecture,
          failure: const NetworkFailure(),
        ),
      ],
    );

    blocTest<AttendanceSessionCubit, AttendanceSessionState>(
      'does nothing while already closing',
      build: buildCubit,
      seed: () => AttendanceSessionOpen(
        session: tOpenSession,
        lecture: tLecture,
        isClosing: true,
      ),
      act: (cubit) => cubit.closeSession(),
      expect: () => const <AttendanceSessionState>[],
      verify: (_) => verifyNever(() => closeAttendanceSession(any())),
    );
  });

  blocTest<AttendanceSessionCubit, AttendanceSessionState>(
    'backToLectures reloads the lectures of the day',
    setUp: () => when(
      () => getProfessorLectures(tProfessorId),
    ).thenAnswer((_) async => Success([tLecture])),
    build: buildCubit,
    seed: () =>
        AttendanceSessionClosed(session: tClosedSession, lecture: tLecture),
    act: (cubit) => cubit.backToLectures(),
    expect: () => [
      const AttendanceSessionLoading(),
      AttendanceSessionLectures(lectures: [tLecture]),
    ],
  );
}
