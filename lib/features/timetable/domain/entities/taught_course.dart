import 'package:equatable/equatable.dart';

/// A course taught by the signed-in professor: the courses they can
/// schedule lectures for.
class TaughtCourse extends Equatable {
  const TaughtCourse({required this.id, required this.code, required this.name});

  /// Id of the Firestore document `courses/{id}`.
  final String id;

  /// e.g. `CS302`.
  final String code;

  /// e.g. `Mobile Application Development`.
  final String name;

  @override
  List<Object?> get props => [id, code, name];
}
