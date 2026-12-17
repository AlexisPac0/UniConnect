import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/attendance/data/datasources/attendance_session_data_source.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/entities/geofence.dart';
import 'package:uniconnect/features/attendance/domain/failures/attendance_failures.dart';
import 'package:uniconnect/features/attendance/domain/repositories/attendance_session_repository.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';

/// [AttendanceSessionRepository] backed by an [AttendanceSessionDataSource].
class AttendanceSessionRepositoryImpl implements AttendanceSessionRepository {
  const AttendanceSessionRepositoryImpl(this._dataSource);

  final AttendanceSessionDataSource _dataSource;

  @override
  Future<Result<AttendanceSession?>> findOpenSession(Lecture lecture) {
    return _guard(() async {
      final model = await _dataSource.findOpenSession(lecture);
      return model?.toEntity();
    });
  }

  @override
  Future<Result<AttendanceSession>> openSession({
    required Lecture lecture,
    required String professorId,
    required Geofence geofence,
    required int tokenRotationIntervalSeconds,
  }) {
    return _guard(() async {
      final model = await _dataSource.openSession(
        lecture: lecture,
        professorId: professorId,
        geofence: geofence,
        tokenRotationIntervalSeconds: tokenRotationIntervalSeconds,
      );
      return model.toEntity();
    });
  }

  @override
  Future<Result<String>> readSessionSecret(String sessionId) {
    return _guard(() => _dataSource.readSessionSecret(sessionId));
  }

  @override
  Future<Result<AttendanceSession>> closeSession(AttendanceSession session) {
    return _guard(() async {
      final model = await _dataSource.closeSession(session.id);
      return model.toEntity();
    });
  }

  /// Runs [action] and turns what it throws into a `Failure`.
  static Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on FirebaseException catch (error) {
      return Failure(switch (error.code) {
        'permission-denied' => const NotLectureProfessorFailure(),
        'unavailable' || 'deadline-exceeded' => const NetworkFailure(),
        _ => UnexpectedFailure(
          message: 'Attendance session error: ${error.code}',
          cause: error,
        ),
      });
    } catch (error) {
      return Failure(
        UnexpectedFailure(message: 'Attendance session error', cause: error),
      );
    }
  }
}
