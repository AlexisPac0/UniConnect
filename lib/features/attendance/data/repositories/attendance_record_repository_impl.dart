import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/data/datasources/attendance_record_data_source.dart';
import 'package:uniconnect/features/attendance/data/models/attendance_record_model.dart';
import 'package:uniconnect/features/attendance/data/models/enrolled_student_model.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_entry.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/entities/live_attendance.dart';
import 'package:uniconnect/features/attendance/domain/repositories/attendance_record_repository.dart';

/// [AttendanceRecordRepository] backed by an [AttendanceRecordDataSource].
class AttendanceRecordRepositoryImpl implements AttendanceRecordRepository {
  const AttendanceRecordRepositoryImpl(this._dataSource);

  final AttendanceRecordDataSource _dataSource;

  /// Joins the enrolled students with the records of the session, once both
  /// are known. The two queries stop when the listener cancels.
  @override
  Stream<Result<LiveAttendance>> watchAttendance(AttendanceSession session) {
    final controller = StreamController<Result<LiveAttendance>>();
    final subscriptions = <StreamSubscription<void>>[];
    LiveDocuments<EnrolledStudentModel>? students;
    LiveDocuments<AttendanceRecordModel>? records;

    Future<void> stop() async {
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
    }

    void update() {
      if ((students, records) case (final students?, final records?)) {
        if (controller.isClosed) return;
        controller.add(Success(_join(students, records)));
      }
    }

    void fail(Object error) {
      if (controller.isClosed) return;
      controller.add(Failure(_failureOf(error)));
      unawaited(stop());
      unawaited(controller.close());
    }

    controller
      ..onListen = () {
        subscriptions
          ..add(
            _dataSource.watchStudents(session.courseId).listen((value) {
              students = value;
              update();
            }, onError: fail),
          )
          ..add(
            _dataSource.watchRecords(session).listen((value) {
              records = value;
              update();
            }, onError: fail),
          );
      }
      ..onCancel = stop;
    return controller.stream;
  }

  /// A student who has left the course keeps their record in the list.
  static LiveAttendance _join(
    LiveDocuments<EnrolledStudentModel> students,
    LiveDocuments<AttendanceRecordModel> records,
  ) {
    final entries = {
      for (final student in students.items)
        student.id: AttendanceEntry(
          studentId: student.id,
          studentName: student.name,
          studentEmail: student.email,
        ),
      for (final record in records.items) record.studentId: record.toEntity(),
    }.values.toList();
    entries.sort((a, b) {
      final byName = a.studentName.toLowerCase().compareTo(
        b.studentName.toLowerCase(),
      );
      return byName != 0 ? byName : a.studentId.compareTo(b.studentId);
    });
    return LiveAttendance(
      entries: entries,
      isFromCache: students.isFromCache || records.isFromCache,
    );
  }

  @override
  Future<Result<void>> correctAttendance({
    required AttendanceSession session,
    required AttendanceEntry entry,
    required bool isPresent,
    required String professorId,
  }) async {
    try {
      await _dataSource.correctRecord(
        session: session,
        entry: entry,
        isPresent: isPresent,
        professorId: professorId,
      );
      return const Success(null);
    } catch (error) {
      return Failure(_failureOf(error));
    }
  }

  static AppFailure _failureOf(Object error) {
    return switch (error) {
      FirebaseException(code: 'permission-denied') => const PermissionFailure(),
      FirebaseException(code: 'unavailable' || 'deadline-exceeded') ||
      TimeoutException() => const NetworkFailure(),
      _ => UnexpectedFailure(message: 'Attendance record error', cause: error),
    };
  }
}
