import 'package:equatable/equatable.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_qr_token.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/entities/geo_location.dart';
import 'package:uniconnect/features/attendance/domain/entities/validated_check_in.dart';
import 'package:uniconnect/features/attendance/domain/failures/attendance_failures.dart';

/// Inputs needed to validate a student check-in in the domain layer
/// (SCRUM-41), independently of the UI and Firebase.
class ValidateCheckInParams extends Equatable {
  const ValidateCheckInParams({
    required this.session,
    required this.sessionSecret,
    required this.token,
    required this.studentId,
    required this.enrolledCourseIds,
    required this.checkedInStudentIds,
    required this.studentLocation,
    this.now,
  });

  final AttendanceSession session;

  /// Base64url-encoded 32-byte signing secret of [session].
  final String sessionSecret;

  /// Raw QR token scanned by the student.
  final String token;

  /// UID of the student attempting to check in.
  final String studentId;

  /// Course ids in which the student is currently enrolled.
  final Set<String> enrolledCourseIds;

  /// Student UIDs who already have a check-in record for [session].
  final Set<String> checkedInStudentIds;

  /// Student's reported coordinates at the time of check-in.
  final GeoLocation studentLocation;

  /// Evaluation timestamp; defaults to the use case clock when omitted.
  final DateTime? now;

  @override
  List<Object?> get props => [
    session,
    sessionSecret,
    token,
    studentId,
    enrolledCourseIds,
    checkedInStudentIds,
    studentLocation,
    now,
  ];
}

/// Validates every student check-in business rule independently of the UI and
/// Firebase (SCRUM-41):
///
/// 1. The attendance session is open.
/// 2. The QR token is validly signed for the session and not expired.
/// 3. The student is enrolled in the session's course.
/// 4. The student has not already checked in to this session.
/// 5. The student's location is inside the session's allowed geofence.
class ValidateCheckIn extends UseCase<ValidatedCheckIn, ValidateCheckInParams> {
  const ValidateCheckIn({DateTime Function()? clock})
    : _clock = clock ?? _systemClock;

  final DateTime Function() _clock;

  static DateTime _systemClock() => DateTime.now().toUtc();

  @override
  Future<Result<ValidatedCheckIn>> call(ValidateCheckInParams params) async {
    return validate(params);
  }

  /// Synchronous validation entry point for callers that already hold all
  /// domain inputs in memory.
  Result<ValidatedCheckIn> validate(ValidateCheckInParams params) {
    final session = params.session;
    final checkedAt = params.now ?? _clock();

    if (!session.isOpen) {
      return const Failure(AttendanceSessionClosedFailure());
    }

    final tokenFailure = _validateToken(
      session: session,
      sessionSecret: params.sessionSecret,
      token: params.token,
      now: checkedAt,
    );
    if (tokenFailure != null) {
      return Failure(tokenFailure);
    }

    final studentId = params.studentId.trim();
    if (studentId.isEmpty ||
        !params.enrolledCourseIds.contains(session.courseId)) {
      return const Failure(StudentNotEnrolledFailure());
    }

    if (params.checkedInStudentIds.contains(studentId)) {
      return const Failure(AlreadyCheckedInFailure());
    }

    if (!session.geofence.contains(params.studentLocation)) {
      return const Failure(OutsideGeofenceFailure());
    }

    final distanceMeters = session.geofence.distanceFrom(
      params.studentLocation,
    );
    return Success(
      ValidatedCheckIn(
        recordId: '${session.id}_$studentId',
        sessionId: session.id,
        lectureId: session.lectureId,
        courseId: session.courseId,
        studentId: studentId,
        checkedInAt: checkedAt,
        location: params.studentLocation,
        distanceMeters: distanceMeters,
      ),
    );
  }

  CheckInFailure? _validateToken({
    required AttendanceSession session,
    required String sessionSecret,
    required String token,
    required DateTime now,
  }) {
    if (session.tokenRotationIntervalSeconds <= 0) {
      return const InvalidQrTokenFailure();
    }
    final AttendanceQrToken verifier;
    try {
      verifier = AttendanceQrToken(sessionSecret);
    } on FormatException {
      return const InvalidQrTokenFailure();
    }

    final status = verifier.verifyStatus(
      token: token,
      sessionId: session.id,
      intervalSeconds: session.tokenRotationIntervalSeconds,
      now: now,
    );
    return switch (status) {
      QrTokenVerificationStatus.valid => null,
      QrTokenVerificationStatus.expired => const QrCodeExpiredFailure(),
      QrTokenVerificationStatus.invalid => const InvalidQrTokenFailure(),
    };
  }
}
