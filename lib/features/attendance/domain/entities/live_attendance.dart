import 'package:equatable/equatable.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_entry.dart';

/// The students of an attendance session at one moment (UC12).
class LiveAttendance extends Equatable {
  const LiveAttendance({required this.entries, this.isFromCache = false});

  /// Every enrolled student, checked in or not, sorted by name.
  final List<AttendanceEntry> entries;

  /// Whether the backend has not confirmed [entries]: the device is offline,
  /// or the first answer is still on its way.
  final bool isFromCache;

  int get presentCount => entries.where((entry) => entry.isPresent).length;

  @override
  List<Object?> get props => [entries, isFromCache];
}
