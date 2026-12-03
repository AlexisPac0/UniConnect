import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/courses/domain/repositories/course_repository.dart';

class SetCourseStudentParams {
  const SetCourseStudentParams({
    required this.courseId,
    required this.studentId,
    required this.assigned,
  });

  final String courseId;
  final String studentId;
  final bool assigned;
}

/// Enrols or removes a student from a course.
class SetCourseStudent extends UseCase<void, SetCourseStudentParams> {
  const SetCourseStudent(this._repository);

  final CourseRepository _repository;

  @override
  Future<Result<void>> call(SetCourseStudentParams params) {
    return _repository.setStudent(
      courseId: params.courseId,
      studentId: params.studentId,
      assigned: params.assigned,
    );
  }
}
