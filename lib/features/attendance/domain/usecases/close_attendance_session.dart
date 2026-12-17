import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/repositories/attendance_session_repository.dart';

/// Closes an attendance session (UC8, SCRUM-37). Once closed, students can
/// no longer check in: `verifyCheckIn` only accepts open sessions.
///
/// Closing a session that is already closed does nothing.
class CloseAttendanceSession
    extends UseCase<AttendanceSession, AttendanceSession> {
  const CloseAttendanceSession(this._repository);

  final AttendanceSessionRepository _repository;

  @override
  Future<Result<AttendanceSession>> call(AttendanceSession session) async {
    if (!session.isOpen) return Success(session);
    return _repository.closeSession(session);
  }
}
