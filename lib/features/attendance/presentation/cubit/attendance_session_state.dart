part of 'attendance_session_cubit.dart';

sealed class AttendanceSessionState extends Equatable {
  const AttendanceSessionState();

  @override
  List<Object?> get props => [];
}

/// Loading the professor's lectures.
final class AttendanceSessionLoading extends AttendanceSessionState {
  const AttendanceSessionLoading();
}

/// The lectures could not be loaded.
final class AttendanceSessionLoadFailure extends AttendanceSessionState {
  const AttendanceSessionLoadFailure(this.failure);

  final AppFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// Today's lectures, to choose the one to take attendance for.
final class AttendanceSessionLectures extends AttendanceSessionState {
  const AttendanceSessionLectures({
    required this.lectures,
    this.opening,
    this.failure,
  });

  final List<Lecture> lectures;

  /// The lecture whose session is being opened.
  final Lecture? opening;

  /// Why the last session could not be opened.
  final AppFailure? failure;

  bool get isOpening => opening != null;

  /// [failure] replaces the previous one; the opening is over.
  AttendanceSessionLectures copyWith({AppFailure? failure}) {
    return AttendanceSessionLectures(lectures: lectures, failure: failure);
  }

  @override
  List<Object?> get props => [lectures, opening, failure];
}

/// The session of [lecture] is open: students can check in.
final class AttendanceSessionOpen extends AttendanceSessionState {
  const AttendanceSessionOpen({
    required this.session,
    required this.lecture,
    this.isClosing = false,
    this.failure,
    this.qrToken,
    this.qrSecondsRemaining,
    this.isQrLoading = false,
    this.qrFailure,
  });

  final AttendanceSession session;
  final Lecture lecture;
  final bool isClosing;

  final String? qrToken;
  final int? qrSecondsRemaining;
  final bool isQrLoading;
  final AppFailure? qrFailure;

  /// Why the session could not be closed.
  final AppFailure? failure;

  /// [failure] replaces the previous one.
  AttendanceSessionOpen copyWith({
    bool? isClosing,
    AppFailure? failure,
    String? qrToken,
    int? qrSecondsRemaining,
    bool? isQrLoading,
    AppFailure? qrFailure,
    bool clearQrFailure = false,
  }) {
    return AttendanceSessionOpen(
      session: session,
      lecture: lecture,
      isClosing: isClosing ?? this.isClosing,
      failure: failure,
      qrToken: qrToken ?? this.qrToken,
      qrSecondsRemaining: qrSecondsRemaining ?? this.qrSecondsRemaining,
      isQrLoading: isQrLoading ?? this.isQrLoading,
      qrFailure: clearQrFailure ? null : qrFailure ?? this.qrFailure,
    );
  }

  @override
  List<Object?> get props => [
    session,
    lecture,
    isClosing,
    failure,
    qrToken,
    qrSecondsRemaining,
    isQrLoading,
    qrFailure,
  ];
}

/// The session of [lecture] has been closed.
final class AttendanceSessionClosed extends AttendanceSessionState {
  const AttendanceSessionClosed({required this.session, required this.lecture});

  final AttendanceSession session;
  final Lecture lecture;

  @override
  List<Object?> get props => [session, lecture];
}
