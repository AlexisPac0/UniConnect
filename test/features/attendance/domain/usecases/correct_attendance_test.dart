import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_entry.dart';
import 'package:uniconnect/features/attendance/domain/entities/live_attendance.dart';
import 'package:uniconnect/features/attendance/domain/repositories/attendance_record_repository.dart';
import 'package:uniconnect/features/attendance/domain/usecases/correct_attendance.dart';
import 'package:uniconnect/features/attendance/domain/usecases/watch_live_attendance.dart';

import '../../fixtures.dart';

class MockAttendanceRecordRepository extends Mock
    implements AttendanceRecordRepository {}

void main() {
  late MockAttendanceRecordRepository repository;

  setUp(() => repository = MockAttendanceRecordRepository());

  CorrectAttendanceParams params(
    AttendanceEntry entry, {
    required bool isPresent,
    String professorId = tProfessorId,
  }) => CorrectAttendanceParams(
    session: tOpenSession,
    entry: entry,
    isPresent: isPresent,
    professorId: professorId,
  );

  for (final (name, entry, isPresent) in [
    ('present to absent', tCheckedIn, false),
    ('absent to present', tCorrected, true),
    ('no check-in to present', tNoCheckIn, true),
  ]) {
    test('corrects $name', () async {
      when(
        () => repository.correctAttendance(
          session: tOpenSession,
          entry: entry,
          isPresent: isPresent,
          professorId: tProfessorId,
        ),
      ).thenAnswer((_) async => const Success(null));

      final result = await CorrectAttendance(repository)(
        params(entry, isPresent: isPresent),
      );

      expect(result.isSuccess, isTrue);
    });
  }

  test('refuses anyone but the professor of the session', () async {
    final result = await CorrectAttendance(repository)(
      params(tCheckedIn, isPresent: false, professorId: 'student'),
    );

    expect(result, const Failure<void>(PermissionFailure()));
    verifyZeroInteractions(repository);
  });

  test('params are compared by value', () {
    expect(
      params(tCheckedIn, isPresent: true),
      params(tCheckedIn, isPresent: true),
    );
  });

  test('WatchLiveAttendance follows the session', () {
    final result = Success(LiveAttendance(entries: [tCheckedIn]));
    when(
      () => repository.watchAttendance(tOpenSession),
    ).thenAnswer((_) => Stream.value(result));

    expect(WatchLiveAttendance(repository)(tOpenSession), emits(result));
  });
}
