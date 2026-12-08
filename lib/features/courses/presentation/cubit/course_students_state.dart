part of 'course_students_cubit.dart';

sealed class CourseStudentsState extends Equatable {
  const CourseStudentsState();
}

final class CourseStudentsLoading extends CourseStudentsState {
  const CourseStudentsLoading();

  @override
  List<Object?> get props => [];
}

/// The list could not be loaded because of [failure]; the dialog
/// translates it.
final class CourseStudentsError extends CourseStudentsState {
  const CourseStudentsError(this.failure);

  final AppFailure failure;

  @override
  List<Object?> get props => [failure];
}

final class CourseStudentsLoaded extends CourseStudentsState {
  const CourseStudentsLoaded({
    required this.students,
    required this.enrolledStudentIds,
    this.busyStudentIds = const {},
    this.failure,
  });

  final List<UserProfile> students;
  final Set<String> enrolledStudentIds;
  final Set<String> busyStudentIds;

  /// Why the last change failed, until the next one; the dialog
  /// translates it.
  final AppFailure? failure;

  CourseStudentsLoaded copyWith({
    Set<String>? enrolledStudentIds,
    Set<String>? busyStudentIds,
    AppFailure? failure,
    bool clearError = false,
  }) {
    return CourseStudentsLoaded(
      students: students,
      enrolledStudentIds: enrolledStudentIds ?? this.enrolledStudentIds,
      busyStudentIds: busyStudentIds ?? this.busyStudentIds,
      failure: clearError ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [
    students,
    enrolledStudentIds,
    busyStudentIds,
    failure,
  ];
}
