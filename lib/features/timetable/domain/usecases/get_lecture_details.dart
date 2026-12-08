import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:uniconnect/features/timetable/domain/repositories/timetable_repository.dart';

/// Loads one lecture, given its id, for its details screen.
///
/// A blank id cannot match any lecture: a [LectureNotFoundFailure] is
/// returned without calling the repository.
class GetLectureDetails extends UseCase<Lecture, String> {
  const GetLectureDetails(this._repository);

  final TimetableRepository _repository;

  @override
  Future<Result<Lecture>> call(String lectureId) async {
    if (lectureId.trim().isEmpty) {
      return const Failure(LectureNotFoundFailure());
    }
    return _repository.getLecture(lectureId);
  }
}
