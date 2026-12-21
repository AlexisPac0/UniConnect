import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/session/app_session.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_qr_token.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/usecases/close_attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/usecases/get_attendance_session_secret.dart';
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
    required GetAttendanceSessionSecret getAttendanceSessionSecret,
    required AppSession session,
    DateTime Function()? now,
  }) : _getProfessorLectures = getProfessorLectures,
       _openAttendanceSession = openAttendanceSession,
       _closeAttendanceSession = closeAttendanceSession,
       _getAttendanceSessionSecret = getAttendanceSessionSecret,
       _session = session,
       _now = now ?? DateTime.now,
       super(const AttendanceSessionLoading());

  final GetProfessorLectures _getProfessorLectures;
  final OpenAttendanceSession _openAttendanceSession;
  final CloseAttendanceSession _closeAttendanceSession;
  final GetAttendanceSessionSecret _getAttendanceSessionSecret;
  final AppSession _session;
  final DateTime Function() _now;

  AttendanceQrToken? _qrSigner;
  Timer? _qrTimer;
  int _qrRequest = 0;

  void _stopQr() {
    _qrRequest++;
    _qrTimer?.cancel();
    _qrTimer = null;
    _qrSigner = null;
  }

  String? get _professorId => switch (_session.state) {
    SessionSignedIn(:final userId) => userId,
    _ => null,
  };

  /// Loads the lectures the professor gives today, cancelled ones left out.
  Future<void> load() async {
    _stopQr();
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

    emit(
      AttendanceSessionLectures(lectures: current.lectures, opening: lecture),
    );
    final result = await _openAttendanceSession(
      OpenAttendanceSessionParams(lecture: lecture, professorId: professorId),
    );
    if (isClosed) return;
    emit(switch (result) {
      Success(value: final session) => AttendanceSessionOpen(
        session: session,
        lecture: lecture,
        isQrLoading: true,
      ),
      Failure(:final failure) => AttendanceSessionLectures(
        lectures: current.lectures,
        failure: failure,
      ),
    });
    if (state is AttendanceSessionOpen) await retryQr();
  }

  /// Loads the secret without putting it into presentation state.
  Future<void> retryQr() async {
    final current = state;
    if (current is! AttendanceSessionOpen || current.isClosing) return;
    _stopQr();
    final request = _qrRequest;
    emit(current.copyWith(isQrLoading: true, clearQrFailure: true));
    final result = await _getAttendanceSessionSecret(current.session.id);
    if (isClosed || request != _qrRequest) return;
    final latest = state;
    if (latest is! AttendanceSessionOpen) return;
    switch (result) {
      case Success(value: final secret):
        try {
          _qrSigner = AttendanceQrToken(secret);
          _updateQr();
          _scheduleQrTick();
        } on FormatException {
          emit(
            latest.copyWith(
              isQrLoading: false,
              qrFailure: const UnexpectedFailure(),
            ),
          );
        }
      case Failure(:final failure):
        emit(latest.copyWith(isQrLoading: false, qrFailure: failure));
    }
  }

  void _scheduleQrTick() {
    if (_qrSigner == null || isClosed) return;
    final delay = 1000 - _now().millisecondsSinceEpoch % 1000;
    _qrTimer = Timer(Duration(milliseconds: delay), () {
      _updateQr();
      _scheduleQrTick();
    });
  }

  void _updateQr() {
    final current = state;
    final signer = _qrSigner;
    if (isClosed || current is! AttendanceSessionOpen || signer == null) return;
    final now = _now();
    final interval = current.session.tokenRotationIntervalSeconds;
    if (interval <= 0) {
      _stopQr();
      emit(
        current.copyWith(
          isQrLoading: false,
          qrFailure: const UnexpectedFailure(),
        ),
      );
      return;
    }
    final seconds = now.millisecondsSinceEpoch ~/ 1000;
    emit(
      current.copyWith(
        failure: current.failure,
        qrToken: signer.generate(
          sessionId: current.session.id,
          intervalSeconds: interval,
          now: now,
        ),
        qrSecondsRemaining: interval - seconds % interval,
        isQrLoading: false,
      ),
    );
  }

  @override
  Future<void> close() {
    _stopQr();
    return super.close();
  }

  /// Closes the open session: students can no longer check in.
  Future<void> closeSession() async {
    final current = state;
    if (current is! AttendanceSessionOpen || current.isClosing) return;

    emit(current.copyWith(isClosing: true));
    final result = await _closeAttendanceSession(current.session);
    if (isClosed) return;
    if (result is Success<AttendanceSession>) _stopQr();
    final latest = state;
    if (latest is! AttendanceSessionOpen) return;
    emit(switch (result) {
      Success(value: final session) => AttendanceSessionClosed(
        session: session,
        lecture: current.lecture,
      ),
      Failure(:final failure) => latest.copyWith(
        isClosing: false,
        failure: failure,
      ),
    });
  }

  /// Goes back to today's lectures once a session is closed.
  Future<void> backToLectures() => load();
}
