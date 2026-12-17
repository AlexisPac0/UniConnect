import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/attendance/domain/repositories/attendance_session_repository.dart';

/// Loads the QR signing secret for the professor's open attendance session.
class GetAttendanceSessionSecret extends UseCase<String, String> {
  const GetAttendanceSessionSecret(this._repository);

  final AttendanceSessionRepository _repository;

  @override
  Future<Result<String>> call(String sessionId) =>
      _repository.readSessionSecret(sessionId);
}
