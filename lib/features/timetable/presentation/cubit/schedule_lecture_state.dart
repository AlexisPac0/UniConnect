part of 'schedule_lecture_cubit.dart';

sealed class ScheduleLectureState extends Equatable {
  const ScheduleLectureState();

  @override
  List<Object?> get props => [];
}

/// Loading the professor's courses.
final class ScheduleLectureLoading extends ScheduleLectureState {
  const ScheduleLectureLoading();
}

/// The courses could not be loaded because of [failure]; the screen
/// translates it.
final class ScheduleLectureLoadFailure extends ScheduleLectureState {
  const ScheduleLectureLoadFailure(this.failure);

  final AppFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The form is shown. [failure] explains why the last attempt failed; the
/// screen translates it.
final class ScheduleLectureReady extends ScheduleLectureState {
  const ScheduleLectureReady({
    required this.courses,
    this.isSubmitting = false,
    this.failure,
  });

  /// Courses taught by the professor. Empty when they teach none yet.
  final List<TaughtCourse> courses;

  final bool isSubmitting;
  final AppFailure? failure;

  ScheduleLectureReady withError(AppFailure failure) {
    return ScheduleLectureReady(courses: courses, failure: failure);
  }

  @override
  List<Object?> get props => [courses, isSubmitting, failure];
}

/// The [lecture] has been scheduled.
final class ScheduleLectureSuccess extends ScheduleLectureState {
  const ScheduleLectureSuccess({required this.lecture, required this.courses});

  final Lecture lecture;

  /// Kept to show the form again without reloading.
  final List<TaughtCourse> courses;

  @override
  List<Object?> get props => [lecture, courses];
}
