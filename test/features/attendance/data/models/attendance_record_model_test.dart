import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/features/attendance/data/models/attendance_record_model.dart';
import 'package:uniconnect/features/attendance/data/models/enrolled_student_model.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_entry.dart';

import '../../fixtures.dart';

void main() {
  Map<String, dynamic> record([Map<String, dynamic> extra = const {}]) => {
    'studentId': 'ivan',
    'studentName': 'Ivan Ivic',
    'studentEmail': 'ivan@uni.test',
    'status': 'present',
    'checkInMethod': 'qr_code',
    'checkInTime': Timestamp.fromDate(DateTime(2026, 12, 17, 9, 12)),
    'isManualCorrection': false,
    ...extra,
  };

  AttendanceEntry entryOf(Map<String, dynamic> map) =>
      AttendanceRecordModel.fromMap('s1_ivan', map).toEntity();

  test('reads a check-in', () {
    expect(entryOf(record()), tCheckedIn);
  });

  test('keeps the check-in time of a corrected record', () {
    expect(
      entryOf(
        record({
          'status': 'absent',
          'isManualCorrection': true,
          'correctedAt': Timestamp.fromDate(DateTime(2026, 12, 17, 9, 40)),
        }),
      ),
      tCorrected,
    );
  });

  test('a record created by a professor has no check-in time', () {
    final entry = entryOf(
      record({'checkInMethod': 'manual_professor', 'isManualCorrection': true}),
    );

    expect(entry.checkInTime, isNull);
    expect(entry.isManualCorrection, isTrue);
  });

  test('a late student is present', () {
    final entry = entryOf(record({'status': 'late'}));

    expect(entry.status, AttendanceStatus.late);
    expect(entry.isPresent, isTrue);
  });

  test('rejects invalid documents', () {
    expect(() => entryOf(record({'status': 'x'})), throwsFormatException);
    expect(() => entryOf(record({'checkInTime': 1})), throwsFormatException);
    expect(
      () => EnrolledStudentModel.fromMap('e1', const {'studentId': 'ivan'}),
      throwsFormatException,
    );
  });

  test('reads an enrolled student', () {
    final student = EnrolledStudentModel.fromMap('ana_c1', const {
      'studentId': 'ana',
      'studentName': 'Ana Anic',
      'studentEmail': 'ana@uni.test',
    });

    expect((student.id, student.name), ('ana', 'Ana Anic'));
    expect(student.email, 'ana@uni.test');
  });
}
