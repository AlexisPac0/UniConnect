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

/// The courses could not be loaded.
final class ScheduleLectureLoadFailure extends ScheduleLectureState {
  const ScheduleLectureLoadFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// The form is shown. [errorMessage] explains why the last attempt failed.
final class ScheduleLectureReady extends ScheduleLectureState {
  const ScheduleLectureReady({
    required this.courses,
    this.isSubmitting = false,
    this.errorMessage,
  });

  /// Courses taught by the professor. Empty when they teach none yet.
  final List<TaughtCourse> courses;

  final bool isSubmitting;
  final String? errorMessage;

  ScheduleLectureReady withError(String message) {
    return ScheduleLectureReady(courses: courses, errorMessage: message);
  }

  @override
  List<Object?> get props => [courses, isSubmitting, errorMessage];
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
