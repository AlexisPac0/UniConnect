import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_entry.dart';

/// An `attendance_records/{sessionId}_{studentId}` document
/// (see docs/specs/firestore-data-model.md).
class AttendanceRecordModel {
  const AttendanceRecordModel({
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
    required this.status,
    required this.checkInMethod,
    required this.checkInTime,
    required this.isManualCorrection,
    this.correctedAt,
  });

  /// Throws a [FormatException] when a field is missing or has a wrong type.
  factory AttendanceRecordModel.fromMap(String id, Map<String, dynamic> map) {
    T read<T>(String key) {
      final value = map[key];
      if (value is T) return value;
      throw FormatException('Invalid record "$id": bad "$key" ($value)');
    }

    return AttendanceRecordModel(
      studentId: read<String>('studentId'),
      studentName: read<String>('studentName'),
      studentEmail: read<String>('studentEmail'),
      status: switch (map['status']) {
        'present' => AttendanceStatus.present,
        'late' => AttendanceStatus.late,
        'absent' => AttendanceStatus.absent,
        final value => throw FormatException(
          'Invalid record "$id": bad status ($value)',
        ),
      },
      checkInMethod: read<String>('checkInMethod'),
      checkInTime: read<Timestamp>('checkInTime').toDate(),
      isManualCorrection: read<bool>('isManualCorrection'),
      correctedAt: read<Timestamp?>('correctedAt')?.toDate(),
    );
  }

  /// [checkInMethod] of a record created by a professor.
  static const String manualMethod = 'manual_professor';

  final String studentId;
  final String studentName;
  final String studentEmail;
  final AttendanceStatus status;
  final String checkInMethod;
  final DateTime checkInTime;
  final bool isManualCorrection;
  final DateTime? correctedAt;

  /// The [checkInTime] of a record created by a professor is the time of the
  /// correction, not a check-in: the entry has none.
  AttendanceEntry toEntity() {
    return AttendanceEntry(
      studentId: studentId,
      studentName: studentName,
      studentEmail: studentEmail,
      status: status,
      checkInTime: checkInMethod == manualMethod ? null : checkInTime,
      isManualCorrection: isManualCorrection,
      correctedAt: correctedAt,
    );
  }
}
