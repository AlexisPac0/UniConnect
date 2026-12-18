import 'package:equatable/equatable.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/timetable/domain/entities/date_range.dart';
import 'package:uniconnect/features/timetable/domain/entities/student_timetable.dart';
import 'package:uniconnect/features/timetable/domain/repositories/timetable_repository.dart';

class StudentTimetableParams extends Equatable {
  const StudentTimetableParams({required this.studentId, required this.range});

  /// User id of the signed-in student.
  final String studentId;

  /// Period to show: a day or a week.
  final DateRange range;

  @override
  List<Object?> get props => [studentId, range];
}

/// Lists the lectures of a student's courses in a period (UC5), sorted by
/// start time.
///
/// A blank student id cannot be signed in: a [PermissionFailure] is returned
/// without calling the repository.
class GetStudentTimetable
    extends UseCase<StudentTimetable, StudentTimetableParams> {
  const GetStudentTimetable(this._repository);

  final TimetableRepository _repository;

  @override
  Future<Result<StudentTimetable>> call(StudentTimetableParams params) async {
    if (params.studentId.trim().isEmpty) {
      return const Failure(PermissionFailure());
    }
    return _repository.getStudentLectures(params.studentId, params.range);
  }
}
