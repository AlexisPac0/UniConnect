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
  });

  final AttendanceSession session;
  final Lecture lecture;
  final bool isClosing;

  /// Why the session could not be closed.
  final AppFailure? failure;

  /// [failure] replaces the previous one.
  AttendanceSessionOpen copyWith({bool isClosing = false, AppFailure? failure}) {
    return AttendanceSessionOpen(
      session: session,
      lecture: lecture,
      isClosing: isClosing,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [session, lecture, isClosing, failure];
}

/// The session of [lecture] has been closed.
final class AttendanceSessionClosed extends AttendanceSessionState {
  const AttendanceSessionClosed({required this.session, required this.lecture});

  final AttendanceSession session;
  final Lecture lecture;

  @override
  List<Object?> get props => [session, lecture];
}
