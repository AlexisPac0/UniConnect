part of 'lecture_details_cubit.dart';

sealed class LectureDetailsState extends Equatable {
  const LectureDetailsState();

  @override
  List<Object?> get props => [];
}

final class LectureDetailsLoading extends LectureDetailsState {
  const LectureDetailsLoading();
}

final class LectureDetailsLoaded extends LectureDetailsState {
  const LectureDetailsLoaded(this.lecture);

  final Lecture lecture;

  @override
  List<Object?> get props => [lecture];
}

/// The lecture does not exist or is not part of the user's courses:
/// retrying would not help.
final class LectureDetailsNotFound extends LectureDetailsState {
  const LectureDetailsNotFound(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// The lecture could not be loaded (network...); the screen offers to retry.
final class LectureDetailsError extends LectureDetailsState {
  const LectureDetailsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
