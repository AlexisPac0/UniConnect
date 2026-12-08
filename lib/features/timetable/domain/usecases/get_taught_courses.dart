import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/timetable/domain/entities/taught_course.dart';
import 'package:uniconnect/features/timetable/domain/repositories/lecture_repository.dart';

/// Returns the courses taught by a professor, given their id.
class GetTaughtCourses extends UseCase<List<TaughtCourse>, String> {
  const GetTaughtCourses(this._repository);

  final LectureRepository _repository;

  @override
  Future<Result<List<TaughtCourse>>> call(String professorId) {
    return _repository.getTaughtCourses(professorId);
  }
}
