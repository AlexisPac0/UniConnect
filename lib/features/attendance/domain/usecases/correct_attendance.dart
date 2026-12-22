import 'package:equatable/equatable.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_entry.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/repositories/attendance_record_repository.dart';

class CorrectAttendanceParams extends Equatable {
  const CorrectAttendanceParams({
    required this.session,
    required this.entry,
    required this.isPresent,
    required this.professorId,
  });

  final AttendanceSession session;
  final AttendanceEntry entry;
  final bool isPresent;

  /// UID of the signed-in professor.
  final String professorId;

  @override
  List<Object?> get props => [session, entry, isPresent, professorId];
}

/// A professor marks a student present or absent by hand (UC12, SCRUM-42).
///
/// Only the professor who opened the session may do it. The security rules
/// enforce it; checking here avoids a request that would be denied.
class CorrectAttendance extends UseCase<void, CorrectAttendanceParams> {
  const CorrectAttendance(this._repository);

  final AttendanceRecordRepository _repository;

  @override
  Future<Result<void>> call(CorrectAttendanceParams params) async {
    if (params.session.professorId != params.professorId) {
      return const Failure(PermissionFailure());
    }
    return _repository.correctAttendance(
      session: params.session,
      entry: params.entry,
      isPresent: params.isPresent,
      professorId: params.professorId,
    );
  }
}
