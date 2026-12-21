import 'package:equatable/equatable.dart';

/// Confirmed attendance check-in returned after QR and location verification.
class AttendanceCheckInResult extends Equatable {
  const AttendanceCheckInResult({
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.lectureId,
    required this.lectureTitle,
  });

  final String courseId;
  final String courseCode;
  final String courseName;
  final String lectureId;
  final String? lectureTitle;

  @override
  List<Object?> get props => [
    courseId,
    courseCode,
    courseName,
    lectureId,
    lectureTitle,
  ];
}
