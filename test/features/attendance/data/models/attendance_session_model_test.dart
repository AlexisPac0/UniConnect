import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/features/attendance/data/models/attendance_session_model.dart';

import '../../fixtures.dart';

void main() {
  Map<String, dynamic> document({Map<String, dynamic> changes = const {}}) {
    return {
      'id': 's1',
      'lectureId': 'l1',
      'courseId': 'c1',
      'professorId': tProfessorId,
      'status': 'open',
      'openedAt': Timestamp.fromDate(DateTime(2026, 12, 17, 9, 5)),
      'tokenRotationIntervalSeconds': 10,
      'geofence': {'latitude': 45.8150, 'longitude': 15.9819, 'radiusMeters': 250},
      ...changes,
    };
  }

  test('reads an open session', () {
    final model = AttendanceSessionModel.fromMap('s1', document());

    expect(model.toEntity(), tOpenSession);
  });

  test('reads a closed session with its closing time', () {
    final model = AttendanceSessionModel.fromMap(
      's1',
      document(
        changes: {
          'status': 'closed',
          'closedAt': Timestamp.fromDate(DateTime(2026, 12, 17, 10, 25)),
        },
      ),
    );

    expect(model.toEntity(), tClosedSession);
  });

  test('accepts whole numbers for the geofence', () {
    final model = AttendanceSessionModel.fromMap(
      's1',
      document(
        changes: {
          'geofence': {'latitude': 46, 'longitude': 16, 'radiusMeters': 100},
        },
      ),
    );

    expect(model.geofence.latitude, 46.0);
    expect(model.geofence.radiusMeters, 100.0);
  });

  test('writes the geofence as the rules expect it', () {
    expect(AttendanceSessionModel.geofenceToMap(tGeofence), {
      'latitude': 45.8150,
      'longitude': 15.9819,
      'radiusMeters': 250.0,
    });
  });

  final invalidChanges = <String, Map<String, dynamic>>{
    'an unknown status': {'status': 'paused'},
    'a missing lecture': {'lectureId': null},
    'a missing opening time': {'openedAt': null},
    'an incomplete geofence': {
      'geofence': {'latitude': 45.8150},
    },
  };
  invalidChanges.forEach((name, changes) {
    test('throws a FormatException for $name', () {
      expect(
        () => AttendanceSessionModel.fromMap('s1', document(changes: changes)),
        throwsFormatException,
      );
    });
  });
}
