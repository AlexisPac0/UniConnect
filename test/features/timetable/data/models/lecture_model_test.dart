import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/features/timetable/data/models/lecture_model.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';

import '../../fixtures.dart';
import '../lecture_documents.dart';

void main() {
  Lecture parse(Map<String, dynamic> map) {
    return LectureModel.fromMap('l1', map).toEntity();
  }

  /// The document of [tMobileLecture] with [changes] applied.
  Map<String, dynamic> documentWith(Map<String, dynamic> changes) {
    return {...lectureDocument(tMobileLecture), ...changes};
  }

  test('reads a scheduled lecture and converts the timestamps', () {
    final lecture = parse(lectureDocument(tMobileLecture));

    expect(lecture, tMobileLecture);
    expect(lecture.startTime, DateTime(2026, 12, 2, 9));
    expect(lecture.startTime.isUtc, isFalse);
  });

  test('reads the previous details of a moved lecture', () {
    expect(
      LectureModel.fromMap(
        'l2',
        lectureDocument(tMovedLecture),
      ).toEntity().previousDetails,
      PreviousLectureDetails(
        room: 'Room A1',
        startTime: DateTime(2026, 12, 1, 13),
        endTime: DateTime(2026, 12, 1, 14, 30),
      ),
    );
  });

  test('reads the reason of a cancelled lecture', () {
    final lecture = LectureModel.fromMap(
      'l3',
      lectureDocument(tCancelledLecture),
    ).toEntity();

    expect(lecture, tCancelledLecture);
    expect(lecture.status, LectureStatus.cancelled);
  });

  test('optional fields may be missing', () {
    final map = lectureDocument(tMobileLecture)
      ..remove('title')
      ..remove('cancellationReason')
      ..remove('previousDetails')
      ..remove('createdAt')
      ..remove('updatedAt');

    final lecture = parse(map);

    expect(lecture.title, isNull);
    expect(lecture.previousDetails, isNull);
    expect(lecture.createdAt, isNull);
  });

  test('reads the server timestamps', () {
    final lecture = parse(
      documentWith({
        'createdAt': Timestamp.fromDate(DateTime(2026, 11, 1)),
        'updatedAt': Timestamp.fromDate(DateTime(2026, 11, 2)),
      }),
    );

    expect(lecture.createdAt, DateTime(2026, 11, 1));
    expect(lecture.updatedAt, DateTime(2026, 11, 2));
  });

  test('reads the three statuses', () {
    expect(
      parse(documentWith({'status': 'scheduled'})).status,
      LectureStatus.scheduled,
    );
    expect(
      parse(documentWith({'status': 'moved'})).status,
      LectureStatus.moved,
    );
    expect(
      parse(documentWith({'status': 'cancelled'})).status,
      LectureStatus.cancelled,
    );
  });

  <String, Map<String, dynamic>>{
    'a missing course id': {'courseId': null},
    'a missing room': {'room': null},
    'a start time that is not a Timestamp': {'startTime': '2026-12-02'},
    'a missing end time': {'endTime': null},
    'an unknown status': {'status': 'postponed'},
    'a title that is not a string': {'title': 42},
    'incomplete previous details': {
      'previousDetails': {'room': 'Room A1'},
    },
  }.forEach((label, changes) {
    test('$label throws a FormatException', () {
      expect(() => parse(documentWith(changes)), throwsFormatException);
    });
  });
}
