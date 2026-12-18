import 'package:equatable/equatable.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';

/// The lectures of a student in a period, and how fresh they are (UC7).
class StudentTimetable extends Equatable {
  const StudentTimetable({
    required this.lectures,
    required this.isOffline,
    this.lastSyncedAt,
  });

  /// Sorted by start time.
  final List<Lecture> lectures;

  /// Whether the server could not be reached: [lectures] are then the last
  /// ones synchronised on this device and may be outdated.
  final bool isOffline;

  /// When the period was last read from the server (its oldest day, if they
  /// differ), or `null` when unknown.
  final DateTime? lastSyncedAt;

  @override
  List<Object?> get props => [lectures, isOffline, lastSyncedAt];
}
