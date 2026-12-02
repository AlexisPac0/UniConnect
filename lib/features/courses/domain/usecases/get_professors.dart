import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/courses/domain/repositories/course_repository.dart';
import 'package:uniconnect/features/profile/domain/entities/user_profile.dart';

/// Lists professor accounts that can be assigned to courses.
class GetProfessors extends UseCase<List<UserProfile>, NoParams> {
  const GetProfessors(this._repository);

  final CourseRepository _repository;

  @override
  Future<Result<List<UserProfile>>> call(NoParams params) {
    return _repository.getProfessors();
  }
}
