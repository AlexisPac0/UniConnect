import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/courses/domain/repositories/course_repository.dart';
import 'package:uniconnect/features/profile/domain/entities/user_profile.dart';

/// Lists student accounts that can be enrolled in courses.
class GetStudents extends UseCase<List<UserProfile>, NoParams> {
  const GetStudents(this._repository);

  final CourseRepository _repository;

  @override
  Future<Result<List<UserProfile>>> call(NoParams params) {
    return _repository.getStudents();
  }
}
