import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/session/app_session.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/usecases/close_attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/usecases/open_attendance_session.dart';
import 'package:uniconnect/features/timetable/domain/entities/date_range.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_professor_lectures.dart';

part 'attendance_session_state.dart';

/// State of the attendance session screen of professors (SCRUM-37): pick one
/// of today's lectures, open its session, then close it.
class AttendanceSessionCubit extends Cubit<AttendanceSessionState> {
  AttendanceSessionCubit({
    required GetProfessorLectures getProfessorLectures,
    required OpenAttendanceSession openAttendanceSession,
    required CloseAttendanceSession closeAttendanceSession,
    required AppSession session,
    DateTime Function()? now,
  }) : _getProfessorLectures = getProfessorLectures,
       _openAttendanceSession = openAttendanceSession,
       _closeAttendanceSession = closeAttendanceSession,
       _session = session,
       _now = now ?? DateTime.now,
       super(const AttendanceSessionLoading());

  final GetProfessorLectures _getProfessorLectures;
  final OpenAttendanceSession _openAttendanceSession;
  final CloseAttendanceSession _closeAttendanceSession;
  final AppSession _session;
  final DateTime Function() _now;

  String? get _professorId => switch (_session.state) {
    SessionSignedIn(:final userId) => userId,
    _ => null,
  };

  /// Loads the lectures the professor gives today, cancelled ones left out.
  Future<void> load() async {
    final professorId = _professorId;
    if (professorId == null) {
      emit(const AttendanceSessionLoadFailure(SignedOutFailure()));
      return;
    }

    emit(const AttendanceSessionLoading());
    final result = await _getProfessorLectures(professorId);
    if (isClosed) return;
    switch (result) {
      case Success(value: final lectures):
        final today = DateRange.day(_now());
        emit(
          AttendanceSessionLectures(
            lectures: [
              for (final lecture in lectures)
                if (today.contains(lecture.startTime) && !lecture.isCancelled)
                  lecture,
            ],
          ),
        );
      case Failure(:final failure):
        emit(AttendanceSessionLoadFailure(failure));
    }
  }

  /// Opens the session of [lecture], or resumes it if it is already open.
  Future<void> open(Lecture lecture) async {
    final current = state;
    final professorId = _professorId;
    if (current is! AttendanceSessionLectures || current.isOpening) return;
    if (professorId == null) {
      emit(current.copyWith(failure: const SignedOutFailure()));
      return;
    }

    emit(AttendanceSessionLectures(lectures: current.lectures, opening: lecture));
    final result = await _openAttendanceSession(
      OpenAttendanceSessionParams(lecture: lecture, professorId: professorId),
    );
    if (isClosed) return;
    emit(switch (result) {
      Success(value: final session) => AttendanceSessionOpen(
        session: session,
        lecture: lecture,
      ),
      Failure(:final failure) => AttendanceSessionLectures(
        lectures: current.lectures,
        failure: failure,
      ),
    });
  }

  /// Closes the open session: students can no longer check in.
  Future<void> closeSession() async {
    final current = state;
    if (current is! AttendanceSessionOpen || current.isClosing) return;

    emit(current.copyWith(isClosing: true));
    final result = await _closeAttendanceSession(current.session);
    if (isClosed) return;
    emit(switch (result) {
      Success(value: final session) => AttendanceSessionClosed(
        session: session,
        lecture: current.lecture,
      ),
      Failure(:final failure) => current.copyWith(failure: failure),
    });
  }

  /// Goes back to today's lectures once a session is closed.
  Future<void> backToLectures() => load();
}
