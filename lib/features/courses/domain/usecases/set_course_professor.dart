import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/courses/domain/entities/course.dart';
import 'package:uniconnect/features/courses/domain/repositories/course_repository.dart';

class SetCourseProfessorParams {
  const SetCourseProfessorParams({
    required this.courseId,
    required this.professorId,
    required this.assigned,
  });

  final String courseId;
  final String professorId;
  final bool assigned;
}

/// Adds or removes a professor from a course.
class SetCourseProfessor extends UseCase<Course, SetCourseProfessorParams> {
  const SetCourseProfessor(this._repository);

  final CourseRepository _repository;

  @override
  Future<Result<Course>> call(SetCourseProfessorParams params) {
    return _repository.setProfessor(
      courseId: params.courseId,
      professorId: params.professorId,
      assigned: params.assigned,
    );
  }
}
