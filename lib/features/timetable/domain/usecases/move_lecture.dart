import 'package:equatable/equatable.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:uniconnect/features/timetable/domain/repositories/lecture_repository.dart';

class MoveLectureParams extends Equatable {
  const MoveLectureParams({
    required this.lecture,
    required this.room,
    required this.startTime,
    required this.endTime,
  });

  final Lecture lecture;
  final String room;
  final DateTime startTime;
  final DateTime endTime;

  @override
  List<Object?> get props => [lecture, room, startTime, endTime];
}

class MoveLecture extends UseCase<Lecture, MoveLectureParams> {
  const MoveLecture(this._repository);

  final LectureRepository _repository;

  @override
  Future<Result<Lecture>> call(MoveLectureParams params) async {
    if (params.lecture.status == LectureStatus.cancelled) {
      return const Failure(
        LectureAlreadyCancelledFailure('A cancelled lecture cannot be moved.'),
      );
    }
    final room = params.room.trim();
    if (room.isEmpty) {
      return const Failure(MissingRoomFailure());
    }
    if (!params.endTime.isAfter(params.startTime)) {
      return const Failure(LectureEndsBeforeStartFailure());
    }
    if (params.lecture.room == room &&
        params.lecture.startTime == params.startTime &&
        params.lecture.endTime == params.endTime) {
      return const Failure(LectureUnchangedFailure());
    }
    return _repository.moveLecture(
      lecture: params.lecture,
      room: room,
      startTime: params.startTime,
      endTime: params.endTime,
    );
  }
}
