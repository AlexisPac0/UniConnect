import 'package:equatable/equatable.dart';

enum AttendanceStatus { present, late, absent }

/// One student in the live list of an attendance session (UC12): what is
/// recorded for them, or nothing yet.
class AttendanceEntry extends Equatable {
  const AttendanceEntry({
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
    this.status,
    this.checkInTime,
    this.isManualCorrection = false,
    this.correctedAt,
  });

  final String studentId;
  final String studentName;
  final String studentEmail;

  /// `null` until the student checks in or the professor sets it.
  final AttendanceStatus? status;

  /// When the student checked in themselves; kept when the professor corrects
  /// the entry, `null` when the student never checked in.
  final DateTime? checkInTime;

  /// Whether a professor set [status] by hand.
  final bool isManualCorrection;
  final DateTime? correctedAt;

  /// A student who came late is present.
  bool get isPresent =>
      status == AttendanceStatus.present || status == AttendanceStatus.late;

  @override
  List<Object?> get props => [
    studentId,
    studentName,
    studentEmail,
    status,
    checkInTime,
    isManualCorrection,
    correctedAt,
  ];
}
