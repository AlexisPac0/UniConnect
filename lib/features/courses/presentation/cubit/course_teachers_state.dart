part of 'course_teachers_cubit.dart';

sealed class CourseTeachersState extends Equatable {
  const CourseTeachersState();
}

final class CourseTeachersLoading extends CourseTeachersState {
  const CourseTeachersLoading();

  @override
  List<Object?> get props => [];
}

final class CourseTeachersError extends CourseTeachersState {
  const CourseTeachersError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class CourseTeachersLoaded extends CourseTeachersState {
  const CourseTeachersLoaded({
    required this.professors,
    required this.assignedProfessorIds,
    this.busyProfessorIds = const {},
    this.errorMessage,
  });

  final List<UserProfile> professors;
  final Set<String> assignedProfessorIds;
  final Set<String> busyProfessorIds;
  final String? errorMessage;

  CourseTeachersLoaded copyWith({
    Set<String>? assignedProfessorIds,
    Set<String>? busyProfessorIds,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CourseTeachersLoaded(
      professors: professors,
      assignedProfessorIds: assignedProfessorIds ?? this.assignedProfessorIds,
      busyProfessorIds: busyProfessorIds ?? this.busyProfessorIds,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    professors,
    assignedProfessorIds,
    busyProfessorIds,
    errorMessage,
  ];
}
