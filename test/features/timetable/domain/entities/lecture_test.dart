import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';

import '../../fixtures.dart';

void main() {
  test('the status getters follow the status', () {
    expect(
      (tMobileLecture.isMoved, tMobileLecture.isCancelled),
      (false, false),
    );
    expect((tMovedLecture.isMoved, tMovedLecture.isCancelled), (true, false));
    expect(
      (tCancelledLecture.isMoved, tCancelledLecture.isCancelled),
      (false, true),
    );
  });

  test('lectures with the same values are equal', () {
    final copy = Lecture(
      id: 'l2',
      courseId: 'c2',
      courseCode: 'MAT101',
      courseName: 'Linear Algebra',
      professorId: 'p2',
      professorName: 'Ivan Novak',
      room: 'Amphi Turing',
      startTime: DateTime(2026, 12, 2, 13),
      endTime: DateTime(2026, 12, 2, 14, 30),
      status: LectureStatus.moved,
      previousDetails: PreviousLectureDetails(
        room: 'Room A1',
        startTime: DateTime(2026, 12, 1, 13),
        endTime: DateTime(2026, 12, 1, 14, 30),
      ),
    );

    expect(copy, tMovedLecture);
    expect(copy == tMobileLecture, isFalse);
  });
}
