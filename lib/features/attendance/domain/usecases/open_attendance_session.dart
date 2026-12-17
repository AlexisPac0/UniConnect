import 'package:equatable/equatable.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/entities/geofence.dart';
import 'package:uniconnect/features/attendance/domain/failures/attendance_failures.dart';
import 'package:uniconnect/features/attendance/domain/repositories/attendance_session_repository.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';

class OpenAttendanceSessionParams extends Equatable {
  const OpenAttendanceSessionParams({
    required this.lecture,
    required this.professorId,
  });

  final Lecture lecture;

  /// UID of the signed-in professor.
  final String professorId;

  @override
  List<Object?> get props => [lecture, professorId];
}

/// A professor opens attendance for one of their lectures (UC8, SCRUM-37).
///
/// There is at most one open session per lecture: if the lecture already
/// has one, it is returned instead of opening a second one.
class OpenAttendanceSession
    extends UseCase<AttendanceSession, OpenAttendanceSessionParams> {
  const OpenAttendanceSession(this._repository);

  /// QR codes change every 10 seconds (firestore-data-model.md).
  static const int tokenRotationIntervalSeconds = 10;

  /// FOI Varaždin campus (Pavlinska 2), as in firestore-data-model.md.
  // TODO(SCRUM-40): use the professor's location when opening the session.
  static const Geofence defaultGeofence = Geofence(
    latitude: 46.3077,
    longitude: 16.3381,
    radiusMeters: 250,
  );

  final AttendanceSessionRepository _repository;

  @override
  Future<Result<AttendanceSession>> call(
    OpenAttendanceSessionParams params,
  ) async {
    final lecture = params.lecture;
    if (lecture.professorId != params.professorId) {
      return const Failure(NotLectureProfessorFailure());
    }
    if (lecture.isCancelled) {
      return const Failure(CancelledLectureFailure());
    }

    final existing = await _repository.findOpenSession(lecture);
    return switch (existing) {
      Failure(:final failure) => Failure(failure),
      Success(value: final session?) => Success(session),
      Success() => await _repository.openSession(
        lecture: lecture,
        professorId: params.professorId,
        geofence: defaultGeofence,
        tokenRotationIntervalSeconds: tokenRotationIntervalSeconds,
      ),
    };
  }
}
