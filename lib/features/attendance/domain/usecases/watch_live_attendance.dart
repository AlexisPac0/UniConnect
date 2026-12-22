import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/entities/live_attendance.dart';
import 'package:uniconnect/features/attendance/domain/repositories/attendance_record_repository.dart';

/// Follows who is present in a session (UC12, SCRUM-42). Not a `UseCase`,
/// which returns a single result.
class WatchLiveAttendance {
  const WatchLiveAttendance(this._repository);

  final AttendanceRecordRepository _repository;

  Stream<Result<LiveAttendance>> call(AttendanceSession session) =>
      _repository.watchAttendance(session);
}
