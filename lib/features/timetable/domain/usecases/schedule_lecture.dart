import 'package:equatable/equatable.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/entities/taught_course.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:uniconnect/features/timetable/domain/repositories/lecture_repository.dart';

/// Input of [ScheduleLecture].
class ScheduleLectureParams extends Equatable {
  const ScheduleLectureParams({
    required this.course,
    required this.professorId,
    required this.professorName,
    required this.room,
    required this.startTime,
    required this.endTime,
    this.title,
  });

  final TaughtCourse course;
  final String professorId;
  final String professorName;
  final String room;
  final DateTime startTime;
  final DateTime endTime;
  final String? title;

  @override
  List<Object?> get props => [
    course,
    professorId,
    professorName,
    room,
    startTime,
    endTime,
    title,
  ];
}

/// A professor schedules a lecture of one of their courses (UC3, SCRUM-32).
///
/// Checks that a room is given and that the lecture ends after it starts.
/// The room and the title are trimmed; an empty title is dropped. That the
/// professor teaches the course is enforced by the Firestore rules.
class ScheduleLecture extends UseCase<Lecture, ScheduleLectureParams> {
  const ScheduleLecture(this._repository);

  final LectureRepository _repository;

  @override
  Future<Result<Lecture>> call(ScheduleLectureParams params) async {
    final room = params.room.trim();
    if (room.isEmpty) {
      return const Failure(InvalidLectureFailure('Please enter a room.'));
    }
    if (!params.endTime.isAfter(params.startTime)) {
      return const Failure(
        InvalidLectureFailure('The lecture must end after it starts.'),
      );
    }
    final title = params.title?.trim();
    return _repository.scheduleLecture(
      course: params.course,
      professorId: params.professorId,
      professorName: params.professorName,
      room: room,
      startTime: params.startTime,
      endTime: params.endTime,
      title: (title == null || title.isEmpty) ? null : title,
    );
  }
}
