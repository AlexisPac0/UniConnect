import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_lecture_details.dart';

part 'lecture_details_state.dart';

/// Loads the lecture shown by the lecture details screen.
class LectureDetailsCubit extends Cubit<LectureDetailsState> {
  LectureDetailsCubit(this._getLectureDetails)
    : super(const LectureDetailsLoading());

  final GetLectureDetails _getLectureDetails;

  Future<void> load(String lectureId) async {
    emit(const LectureDetailsLoading());
    final result = await _getLectureDetails(lectureId);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => LectureDetailsLoaded(value),
      Failure(failure: LectureNotFoundFailure()) =>
        const LectureDetailsNotFound(),
      Failure(:final failure) => LectureDetailsError(failure),
    });
  }
}
