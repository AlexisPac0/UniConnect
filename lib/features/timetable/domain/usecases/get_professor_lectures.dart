import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/repositories/lecture_repository.dart';

class GetProfessorLectures extends UseCase<List<Lecture>, String> {
  const GetProfessorLectures(this._repository);

  final LectureRepository _repository;

  @override
  Future<Result<List<Lecture>>> call(String professorId) {
    return _repository.getProfessorLectures(professorId);
  }
}
