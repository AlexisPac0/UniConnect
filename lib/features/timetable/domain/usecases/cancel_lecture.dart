import 'package:equatable/equatable.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:uniconnect/features/timetable/domain/repositories/lecture_repository.dart';

class CancelLectureParams extends Equatable {
  const CancelLectureParams({required this.lecture, this.reason});

  final Lecture lecture;
  final String? reason;

  @override
  List<Object?> get props => [lecture, reason];
}

class CancelLecture extends UseCase<Lecture, CancelLectureParams> {
  const CancelLecture(this._repository);

  final LectureRepository _repository;

  @override
  Future<Result<Lecture>> call(CancelLectureParams params) async {
    if (params.lecture.status == LectureStatus.cancelled) {
      return const Failure(LectureAlreadyCancelledFailure());
    }
    final reason = params.reason?.trim();
    return _repository.cancelLecture(
      lecture: params.lecture,
      reason: (reason == null || reason.isEmpty) ? null : reason,
    );
  }
}
