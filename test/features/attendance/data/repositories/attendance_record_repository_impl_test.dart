import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/data/datasources/attendance_record_data_source.dart';
import 'package:uniconnect/features/attendance/data/models/attendance_record_model.dart';
import 'package:uniconnect/features/attendance/data/models/enrolled_student_model.dart';
import 'package:uniconnect/features/attendance/data/repositories/attendance_record_repository_impl.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_entry.dart';
import 'package:uniconnect/features/attendance/domain/entities/live_attendance.dart';

import '../../fixtures.dart';

class MockAttendanceRecordDataSource extends Mock
    implements AttendanceRecordDataSource {}

AttendanceRecordModel recordOf(AttendanceEntry entry) {
  return AttendanceRecordModel(
    studentId: entry.studentId,
    studentName: entry.studentName,
    studentEmail: entry.studentEmail,
    status: entry.status!,
    checkInMethod: 'qr_code',
    checkInTime: entry.checkInTime!,
    isManualCorrection: entry.isManualCorrection,
    correctedAt: entry.correctedAt,
  );
}

FirebaseException firebaseError(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

void main() {
  late MockAttendanceRecordDataSource dataSource;
  late AttendanceRecordRepositoryImpl repository;

  setUp(() {
    dataSource = MockAttendanceRecordDataSource();
    repository = AttendanceRecordRepositoryImpl(dataSource);
  });

  group('watchAttendance', () {
    late StreamController<LiveDocuments<EnrolledStudentModel>> students;
    late StreamController<LiveDocuments<AttendanceRecordModel>> records;
    late List<Result<LiveAttendance>> results;
    late StreamSubscription<void> subscription;
    var isDone = false;

    setUp(() {
      students = StreamController();
      records = StreamController();
      results = [];
      isDone = false;
      when(
        () => dataSource.watchStudents('c1'),
      ).thenAnswer((_) => students.stream);
      when(
        () => dataSource.watchRecords(tOpenSession),
      ).thenAnswer((_) => records.stream);
      subscription = repository
          .watchAttendance(tOpenSession)
          .listen(results.add, onDone: () => isDone = true);
    });

    void addStudents() => students.add((
      items: const [
        EnrolledStudentModel(
          id: 'ivan',
          name: 'Ivan Ivic',
          email: 'ivan@uni.test',
        ),
        EnrolledStudentModel(
          id: 'ana',
          name: 'Ana Anic',
          email: 'ana@uni.test',
        ),
      ],
      isFromCache: false,
    ));

    void addRecords(List<AttendanceEntry> entries, {bool fromCache = false}) =>
        records.add((
          items: [for (final entry in entries) recordOf(entry)],
          isFromCache: fromCache,
        ));

    test('lists every student, then the check-in that arrives', () async {
      addStudents();
      await pumpEventQueue();
      expect(results, isEmpty, reason: 'records not known yet');

      addRecords([]);
      await pumpEventQueue();
      addRecords([tCheckedIn]);
      await pumpEventQueue();

      expect(results, hasLength(2));
      final before = (results.first as Success<LiveAttendance>).value;
      expect(before.presentCount, 0);
      expect(before.entries.map((e) => e.studentId), ['ana', 'ivan']);
      expect(
        results.last,
        Success(LiveAttendance(entries: [tNoCheckIn, tCheckedIn])),
      );
    });

    test('keeps the record of a student who left the course', () async {
      students.add((items: const [], isFromCache: false));
      addRecords([tCorrected]);
      await pumpEventQueue();

      expect(results.last, Success(LiveAttendance(entries: [tCorrected])));
    });

    test('tells when the list is not confirmed by the server', () async {
      addStudents();
      addRecords([tCheckedIn], fromCache: true);
      await pumpEventQueue();

      expect(
        (results.last as Success<LiveAttendance>).value.isFromCache,
        isTrue,
      );
    });

    test('ends with a failure when access is denied', () async {
      addStudents();
      records.addError(firebaseError('permission-denied'));
      await pumpEventQueue();

      expect(results, [const Failure<LiveAttendance>(PermissionFailure())]);
      expect(isDone, isTrue);
      expect(students.hasListener, isFalse);
    });

    test('stops both queries when cancelled', () async {
      expect((students.hasListener, records.hasListener), (true, true));

      await subscription.cancel();

      expect((students.hasListener, records.hasListener), (false, false));
    });
  });

  group('correctAttendance', () {
    When<Future<void>> whenCorrected() => when(
      () => dataSource.correctRecord(
        session: tOpenSession,
        entry: tCheckedIn,
        isPresent: false,
        professorId: tProfessorId,
      ),
    );

    Future<Result<void>> correct() => repository.correctAttendance(
      session: tOpenSession,
      entry: tCheckedIn,
      isPresent: false,
      professorId: tProfessorId,
    );

    test('succeeds', () async {
      whenCorrected().thenAnswer((_) async {});

      expect((await correct()).isSuccess, isTrue);
    });

    for (final (error, matcher) in [
      (firebaseError('permission-denied'), isA<PermissionFailure>()),
      (firebaseError('unavailable'), isA<NetworkFailure>()),
      (firebaseError('deadline-exceeded'), isA<NetworkFailure>()),
      (TimeoutException('slow'), isA<NetworkFailure>()),
      (StateError('bad'), isA<UnexpectedFailure>()),
    ]) {
      test('maps $error', () async {
        whenCorrected().thenAnswer((_) async => throw error);

        expect(((await correct()) as Failure<void>).failure, matcher);
      });
    }
  });
}
