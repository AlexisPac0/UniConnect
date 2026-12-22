import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_entry.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/entities/live_attendance.dart';

/// Access to who attended a session.
abstract interface class AttendanceRecordRepository {
  /// Emits the attendance of [session], then again after each change. Ends
  /// after a `Failure`: listen again to retry.
  Stream<Result<LiveAttendance>> watchAttendance(AttendanceSession session);

  /// Records that [professorId] set the student of [entry] present or absent.
  /// The original check-in, if any, is kept. Fails when offline.
  Future<Result<void>> correctAttendance({
    required AttendanceSession session,
    required AttendanceEntry entry,
    required bool isPresent,
    required String professorId,
  });
}
