import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/repositories/lecture_repository.dart';

class GetStudentLectures extends UseCase<List<Lecture>, String> {
  const GetStudentLectures(this._repository);

  final LectureRepository _repository;

  @override
  Future<Result<List<Lecture>>> call(String studentId) {
    return _repository.getStudentLectures(studentId);
  }
}
