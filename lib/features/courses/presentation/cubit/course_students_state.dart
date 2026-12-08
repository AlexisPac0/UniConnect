part of 'course_students_cubit.dart';

sealed class CourseStudentsState extends Equatable {
  const CourseStudentsState();
}

final class CourseStudentsLoading extends CourseStudentsState {
  const CourseStudentsLoading();

  @override
  List<Object?> get props => [];
}

final class CourseStudentsError extends CourseStudentsState {
  const CourseStudentsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class CourseStudentsLoaded extends CourseStudentsState {
  const CourseStudentsLoaded({
    required this.students,
    required this.enrolledStudentIds,
    this.busyStudentIds = const {},
    this.errorMessage,
  });

  final List<UserProfile> students;
  final Set<String> enrolledStudentIds;
  final Set<String> busyStudentIds;
  final String? errorMessage;

  CourseStudentsLoaded copyWith({
    Set<String>? enrolledStudentIds,
    Set<String>? busyStudentIds,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CourseStudentsLoaded(
      students: students,
      enrolledStudentIds: enrolledStudentIds ?? this.enrolledStudentIds,
      busyStudentIds: busyStudentIds ?? this.busyStudentIds,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    students,
    enrolledStudentIds,
    busyStudentIds,
    errorMessage,
  ];
}
