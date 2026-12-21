import 'package:cloud_functions/cloud_functions.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_check_in_result.dart';

abstract interface class AttendanceCheckInDataSource {
  Future<AttendanceCheckInResult> checkIn({
    required String token,
    required double latitude,
    required double longitude,
  });
}

class CallableAttendanceCheckInDataSource
    implements AttendanceCheckInDataSource {
  CallableAttendanceCheckInDataSource(this._functions);

  final FirebaseFunctions _functions;

  @override
  Future<AttendanceCheckInResult> checkIn({
    required String token,
    required double latitude,
    required double longitude,
  }) async {
    final callable = _functions.httpsCallable('verifyCheckIn');
    final response = await callable({
      'token': token,
      'latitude': latitude,
      'longitude': longitude,
    });
    final data = Map<String, dynamic>.from(response.data as Map);
    return AttendanceCheckInResult(
      courseId: data['courseId'] as String,
      courseCode: data['courseCode'] as String,
      courseName: data['courseName'] as String,
      lectureId: data['lectureId'] as String,
      lectureTitle: data['lectureTitle'] as String?,
    );
  }
}
