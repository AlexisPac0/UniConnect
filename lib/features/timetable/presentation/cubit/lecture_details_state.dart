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
  const LectureDetailsNotFound();
}

/// The lecture could not be loaded because of [failure] (network...); the
/// screen translates it and offers to retry.
final class LectureDetailsError extends LectureDetailsState {
  const LectureDetailsError(this.failure);

  final AppFailure failure;

  @override
  List<Object?> get props => [failure];
}
