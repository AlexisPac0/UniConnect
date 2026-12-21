import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_qr_token.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/entities/geo_location.dart';
import 'package:uniconnect/features/attendance/domain/entities/geofence.dart';
import 'package:uniconnect/features/attendance/domain/entities/validated_check_in.dart';
import 'package:uniconnect/features/attendance/domain/failures/attendance_failures.dart';
import 'package:uniconnect/features/attendance/domain/usecases/validate_check_in.dart';

import '../../fixtures.dart';

void main() {
  final now = DateTime.utc(2026, 12, 17, 10);
  final signer = AttendanceQrToken(tSessionSecret);

  String tokenAt(DateTime time, {String sessionId = 's1'}) => signer.generate(
    sessionId: sessionId,
    intervalSeconds: tOpenSession.tokenRotationIntervalSeconds,
    now: time,
  );

  ValidateCheckInParams buildParams({
    AttendanceSession? session,
    String? sessionSecret,
    String? token,
    String studentId = tStudentId,
    Set<String> enrolledCourseIds = const {'c1', 'c2'},
    Set<String> checkedInStudentIds = const {},
    GeoLocation studentLocation = tInsideLocation,
    DateTime? evaluatedAt,
  }) {
    final targetSession = session ?? tOpenSession;
    return ValidateCheckInParams(
      session: targetSession,
      sessionSecret: sessionSecret ?? tSessionSecret,
      token: token ?? tokenAt(now, sessionId: targetSession.id),
      studentId: studentId,
      enrolledCourseIds: enrolledCourseIds,
      checkedInStudentIds: checkedInStudentIds,
      studentLocation: studentLocation,
      now: evaluatedAt ?? now,
    );
  }

  late ValidateCheckIn useCase;

  setUp(() {
    useCase = ValidateCheckIn(clock: () => now);
  });

  group('happy path', () {
    test('accepts a valid check-in when all five rules pass', () async {
      final result = await useCase(buildParams());

      expect(result, isA<Success<ValidatedCheckIn>>());
      final validated = (result as Success<ValidatedCheckIn>).value;
      expect(validated.recordId, '${tOpenSession.id}_$tStudentId');
      expect(validated.sessionId, tOpenSession.id);
      expect(validated.lectureId, tOpenSession.lectureId);
      expect(validated.courseId, tOpenSession.courseId);
      expect(validated.studentId, tStudentId);
      expect(validated.checkedInAt, now);
      expect(validated.location, tInsideLocation);
      expect(
        validated.distanceMeters,
        closeTo(tGeofence.distanceFrom(tInsideLocation), 1e-6),
      );
      expect(validated.distanceMeters, lessThanOrEqualTo(tGeofence.radiusMeters));
    });

    test('accepts a token from the previous rotation window', () async {
      final previousWindowToken = tokenAt(
        now.subtract(const Duration(seconds: 10)),
      );

      final result = await useCase(buildParams(token: previousWindowToken));

      expect(result.isSuccess, isTrue);
    });

    test('uses the injected clock when now is omitted in params', () async {
      final params = ValidateCheckInParams(
        session: tOpenSession,
        sessionSecret: tSessionSecret,
        token: tokenAt(now),
        studentId: ' $tStudentId ',
        enrolledCourseIds: const {'c1'},
        checkedInStudentIds: const {'st2'},
        studentLocation: tGeofence.center,
      );

      final result = await useCase(params);

      expect(
        result,
        Success(
          ValidatedCheckIn(
            recordId: '${tOpenSession.id}_$tStudentId',
            sessionId: tOpenSession.id,
            lectureId: tOpenSession.lectureId,
            courseId: tOpenSession.courseId,
            studentId: tStudentId,
            checkedInAt: now,
            location: tGeofence.center,
            distanceMeters: 0,
          ),
        ),
      );
    });

    test('uses system clock by default when no clock is provided', () async {
      const defaultClockUseCase = ValidateCheckIn();
      final currentTime = DateTime.now().toUtc();
      final params = ValidateCheckInParams(
        session: tOpenSession,
        sessionSecret: tSessionSecret,
        token: tokenAt(currentTime),
        studentId: tStudentId,
        enrolledCourseIds: const {'c1'},
        checkedInStudentIds: const {},
        studentLocation: tGeofence.center,
      );

      final result = await defaultClockUseCase(params);

      expect(result.isSuccess, isTrue);
    });
  });

  group('rule 1: session open', () {
    test('refuses a closed attendance session', () async {
      final result = await useCase(buildParams(session: tClosedSession));

      expect(
        result,
        const Failure<ValidatedCheckIn>(AttendanceSessionClosedFailure()),
      );
    });
  });

  group('rule 2: token valid and not expired', () {
    test('refuses an expired token with QrCodeExpiredFailure', () async {
      final expiredToken = tokenAt(now.subtract(const Duration(seconds: 20)));

      final result = await useCase(buildParams(token: expiredToken));

      expect(result, const Failure<ValidatedCheckIn>(QrCodeExpiredFailure()));
    });

    test('refuses a future token with InvalidQrTokenFailure', () async {
      final futureToken = tokenAt(now.add(const Duration(seconds: 10)));

      final result = await useCase(buildParams(token: futureToken));

      expect(result, const Failure<ValidatedCheckIn>(InvalidQrTokenFailure()));
    });

    test('refuses a malformed or empty token', () async {
      expect(
        await useCase(buildParams(token: '')),
        const Failure<ValidatedCheckIn>(InvalidQrTokenFailure()),
      );
      expect(
        await useCase(buildParams(token: 'not-a-valid-token')),
        const Failure<ValidatedCheckIn>(InvalidQrTokenFailure()),
      );
    });

    test('refuses a token signed for another session', () async {
      final otherSessionToken = tokenAt(now, sessionId: 's2');

      final result = await useCase(buildParams(token: otherSessionToken));

      expect(result, const Failure<ValidatedCheckIn>(InvalidQrTokenFailure()));
    });

    test('refuses a token signed with a different secret', () async {
      final otherSecret = base64UrlEncode(List<int>.filled(32, 9));
      final forgedToken = AttendanceQrToken(otherSecret).generate(
        sessionId: tOpenSession.id,
        intervalSeconds: tOpenSession.tokenRotationIntervalSeconds,
        now: now,
      );

      final result = await useCase(buildParams(token: forgedToken));

      expect(result, const Failure<ValidatedCheckIn>(InvalidQrTokenFailure()));
    });

    test('refuses a tampered token even from an expired window', () async {
      final expired = tokenAt(now.subtract(const Duration(seconds: 30)));
      final parts = expired.split('.');
      final signature = parts[3];
      parts[3] =
          '${signature.startsWith('A') ? 'B' : 'A'}${signature.substring(1)}';

      final result = await useCase(buildParams(token: parts.join('.')));

      expect(result, const Failure<ValidatedCheckIn>(InvalidQrTokenFailure()));
    });

    test('returns InvalidQrTokenFailure when session secret is malformed',
        () async {
      final result = await useCase(buildParams(sessionSecret: 'short'));

      expect(result, const Failure<ValidatedCheckIn>(InvalidQrTokenFailure()));
    });

    test('returns InvalidQrTokenFailure when rotation interval is non-positive',
        () async {
      final badIntervalSession = AttendanceSession(
        id: tOpenSession.id,
        lectureId: tOpenSession.lectureId,
        courseId: tOpenSession.courseId,
        professorId: tOpenSession.professorId,
        status: AttendanceSessionStatus.open,
        openedAt: tOpenSession.openedAt,
        tokenRotationIntervalSeconds: 0,
        geofence: tOpenSession.geofence,
      );

      final result = await useCase(buildParams(session: badIntervalSession));

      expect(result, const Failure<ValidatedCheckIn>(InvalidQrTokenFailure()));
    });
  });

  group('rule 3: student enrolled in course', () {
    test('refuses a student not enrolled in the session course', () async {
      final result = await useCase(
        buildParams(enrolledCourseIds: const {'c2', 'c3'}),
      );

      expect(
        result,
        const Failure<ValidatedCheckIn>(StudentNotEnrolledFailure()),
      );
    });

    test('refuses when enrolled courses are empty or student id is blank',
        () async {
      expect(
        await useCase(buildParams(enrolledCourseIds: const {})),
        const Failure<ValidatedCheckIn>(StudentNotEnrolledFailure()),
      );
      expect(
        await useCase(buildParams(studentId: '   ')),
        const Failure<ValidatedCheckIn>(StudentNotEnrolledFailure()),
      );
    });
  });

  group('rule 4: only one check-in per student per session', () {
    test('refuses a student who has already checked in to the session',
        () async {
      final result = await useCase(
        buildParams(checkedInStudentIds: const {tStudentId, 'st2'}),
      );

      expect(
        result,
        const Failure<ValidatedCheckIn>(AlreadyCheckedInFailure()),
      );
    });

    test('allows check-in when only other students have checked in', () async {
      final result = await useCase(
        buildParams(checkedInStudentIds: const {'st2', 'st3'}),
      );

      expect(result.isSuccess, isTrue);
    });
  });

  group('rule 5: location inside the allowed area', () {
    test('refuses a student outside the session geofence', () async {
      final result = await useCase(
        buildParams(studentLocation: tOutsideLocation),
      );

      expect(result, const Failure<ValidatedCheckIn>(OutsideGeofenceFailure()));
    });

    test('refuses invalid student coordinates', () async {
      const invalidLocation = GeoLocation(latitude: 95, longitude: 15.9819);

      final result = await useCase(
        buildParams(studentLocation: invalidLocation),
      );

      expect(result, const Failure<ValidatedCheckIn>(OutsideGeofenceFailure()));
    });

    test('refuses when session geofence has a non-positive radius', () async {
      final badGeofenceSession = AttendanceSession(
        id: tOpenSession.id,
        lectureId: tOpenSession.lectureId,
        courseId: tOpenSession.courseId,
        professorId: tOpenSession.professorId,
        status: AttendanceSessionStatus.open,
        openedAt: tOpenSession.openedAt,
        tokenRotationIntervalSeconds: tOpenSession.tokenRotationIntervalSeconds,
        geofence: const Geofence(
          latitude: 45.8150,
          longitude: 15.9819,
          radiusMeters: 0,
        ),
      );

      final result = await useCase(
        buildParams(
          session: badGeofenceSession,
          studentLocation: tGeofence.center,
        ),
      );

      expect(result, const Failure<ValidatedCheckIn>(OutsideGeofenceFailure()));
    });
  });

  group('rule precedence and value objects', () {
    test('evaluates rules in deterministic order', () async {
      // Closed session fails before token, enrolment, duplicate, and geofence.
      expect(
        await useCase(
          buildParams(
            session: tClosedSession,
            token: 'invalid',
            enrolledCourseIds: const {},
            checkedInStudentIds: const {tStudentId},
            studentLocation: tOutsideLocation,
          ),
        ),
        const Failure<ValidatedCheckIn>(AttendanceSessionClosedFailure()),
      );

      // Invalid token fails before enrolment, duplicate, and geofence.
      expect(
        await useCase(
          buildParams(
            token: 'invalid',
            enrolledCourseIds: const {},
            checkedInStudentIds: const {tStudentId},
            studentLocation: tOutsideLocation,
          ),
        ),
        const Failure<ValidatedCheckIn>(InvalidQrTokenFailure()),
      );

      // Enrolment fails before duplicate check and geofence.
      expect(
        await useCase(
          buildParams(
            enrolledCourseIds: const {},
            checkedInStudentIds: const {tStudentId},
            studentLocation: tOutsideLocation,
          ),
        ),
        const Failure<ValidatedCheckIn>(StudentNotEnrolledFailure()),
      );

      // Duplicate check fails before geofence.
      expect(
        await useCase(
          buildParams(
            checkedInStudentIds: const {tStudentId},
            studentLocation: tOutsideLocation,
          ),
        ),
        const Failure<ValidatedCheckIn>(AlreadyCheckedInFailure()),
      );
    });

    test('ValidateCheckInParams supports value equality', () {
      expect(buildParams(), buildParams());
      expect(buildParams(studentId: 'st1'), isNot(buildParams(studentId: 'st2')));
    });
  });
}
