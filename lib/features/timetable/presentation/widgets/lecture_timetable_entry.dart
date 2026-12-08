import 'package:timetable_view_core/timetable_view_core.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/presentation/cubit/timetable_cubit.dart';

/// A [Lecture] as the timetable views see it.
extension LectureTimetableEntry on Lecture {
  TimetableEntry toTimetableEntry() {
    return TimetableEntry(
      id: id,
      courseCode: courseCode,
      courseName: courseName,
      room: room,
      start: startTime,
      end: endTime,
      status: switch (status) {
        LectureStatus.scheduled => TimetableEntryStatus.scheduled,
        LectureStatus.moved => TimetableEntryStatus.moved,
        LectureStatus.cancelled => TimetableEntryStatus.cancelled,
      },
    );
  }
}

extension TimetableEntryLectureStatus on TimetableEntryStatus {
  LectureStatus get lectureStatus => switch (this) {
    TimetableEntryStatus.scheduled => LectureStatus.scheduled,
    TimetableEntryStatus.moved => LectureStatus.moved,
    TimetableEntryStatus.cancelled => LectureStatus.cancelled,
  };
}

/// The loaded period as the timetable views see it.
extension TimetableLoadedLayoutData on TimetableLoaded {
  TimetableLayoutData toLayoutData() {
    return TimetableLayoutData(
      period: switch (mode) {
        TimetableMode.day => TimetablePeriod.day,
        TimetableMode.week => TimetablePeriod.week,
      },
      start: range.start,
      end: range.end,
      today: today,
      entries: [for (final lecture in lectures) lecture.toTimetableEntry()],
    );
  }
}
