import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/courses/domain/repositories/course_repository.dart';

/// Lists the student ids enrolled in a course.
class GetEnrolledStudentIds extends UseCase<List<String>, String> {
  const GetEnrolledStudentIds(this._repository);

  final CourseRepository _repository;

  @override
  Future<Result<List<String>>> call(String courseId) {
    return _repository.getEnrolledStudentIds(courseId);
  }
}
