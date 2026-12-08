import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/session/app_session.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/entities/taught_course.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_taught_courses.dart';
import 'package:uniconnect/features/timetable/domain/usecases/schedule_lecture.dart';

part 'schedule_lecture_state.dart';

/// State of the "Schedule a lecture" screen (SCRUM-32), for the signed-in
/// professor of the [AppSession].
class ScheduleLectureCubit extends Cubit<ScheduleLectureState> {
  ScheduleLectureCubit({
    required GetTaughtCourses getTaughtCourses,
    required ScheduleLecture scheduleLecture,
    required AppSession session,
  }) : _getTaughtCourses = getTaughtCourses,
       _scheduleLecture = scheduleLecture,
       _session = session,
       super(const ScheduleLectureLoading());

  final GetTaughtCourses _getTaughtCourses;
  final ScheduleLecture _scheduleLecture;
  final AppSession _session;

  /// Loads the courses the professor can schedule lectures for.
  Future<void> load() async {
    final session = _session.state;
    if (session is! SessionSignedIn) {
      emit(const ScheduleLectureLoadFailure(SignedOutFailure()));
      return;
    }

    emit(const ScheduleLectureLoading());
    final result = await _getTaughtCourses(session.userId);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => ScheduleLectureReady(courses: value),
      Failure(:final failure) => ScheduleLectureLoadFailure(failure),
    });
  }

  /// Schedules a lecture. Only works once the courses are loaded, and not
  /// while a previous request is running.
  Future<void> submit({
    required TaughtCourse course,
    required String room,
    required DateTime startTime,
    required DateTime endTime,
    String? title,
  }) async {
    final current = state;
    final session = _session.state;
    if (current is! ScheduleLectureReady || current.isSubmitting) return;
    if (session is! SessionSignedIn) {
      emit(current.withError(const SignedOutFailure()));
      return;
    }

    emit(ScheduleLectureReady(courses: current.courses, isSubmitting: true));
    final result = await _scheduleLecture(
      ScheduleLectureParams(
        course: course,
        professorId: session.userId,
        professorName: session.displayName,
        room: room,
        startTime: startTime,
        endTime: endTime,
        title: title,
      ),
    );
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => ScheduleLectureSuccess(
        lecture: value,
        courses: current.courses,
      ),
      Failure(:final failure) => current.withError(failure),
    });
  }

  /// Shows the empty form again, after a lecture has been scheduled.
  void scheduleAnother() {
    final current = state;
    if (current is ScheduleLectureSuccess) {
      emit(ScheduleLectureReady(courses: current.courses));
    }
  }
}
