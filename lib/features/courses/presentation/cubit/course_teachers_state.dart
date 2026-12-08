part of 'course_teachers_cubit.dart';

sealed class CourseTeachersState extends Equatable {
  const CourseTeachersState();
}

final class CourseTeachersLoading extends CourseTeachersState {
  const CourseTeachersLoading();

  @override
  List<Object?> get props => [];
}

/// The list could not be loaded because of [failure]; the dialog
/// translates it.
final class CourseTeachersError extends CourseTeachersState {
  const CourseTeachersError(this.failure);

  final AppFailure failure;

  @override
  List<Object?> get props => [failure];
}

final class CourseTeachersLoaded extends CourseTeachersState {
  const CourseTeachersLoaded({
    required this.professors,
    required this.assignedProfessorIds,
    this.busyProfessorIds = const {},
    this.failure,
  });

  final List<UserProfile> professors;
  final Set<String> assignedProfessorIds;
  final Set<String> busyProfessorIds;

  /// Why the last change failed, until the next one; the dialog
  /// translates it.
  final AppFailure? failure;

  CourseTeachersLoaded copyWith({
    Set<String>? assignedProfessorIds,
    Set<String>? busyProfessorIds,
    AppFailure? failure,
    bool clearError = false,
  }) {
    return CourseTeachersLoaded(
      professors: professors,
      assignedProfessorIds: assignedProfessorIds ?? this.assignedProfessorIds,
      busyProfessorIds: busyProfessorIds ?? this.busyProfessorIds,
      failure: clearError ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [
    professors,
    assignedProfessorIds,
    busyProfessorIds,
    failure,
  ];
}
