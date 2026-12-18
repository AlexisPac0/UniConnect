part of 'timetable_cubit.dart';

enum TimetableMode { day, week }

typedef TimetableDay = ({DateTime day, List<Lecture> lectures});

sealed class TimetableState extends Equatable {
  const TimetableState({
    required this.mode,
    required this.date,
    required this.today,
  });

  final TimetableMode mode;
  final DateTime date;
  final DateTime today;

  DateRange get range => rangeOf(mode, date);

  static DateRange rangeOf(TimetableMode mode, DateTime date) {
    return switch (mode) {
      TimetableMode.day => DateRange.day(date),
      TimetableMode.week => DateRange.week(date),
    };
  }

  @override
  List<Object?> get props => [mode, date, today];
}

final class TimetableLoading extends TimetableState {
  const TimetableLoading({
    required super.mode,
    required super.date,
    required super.today,
  });
}

final class TimetableLoadError extends TimetableState {
  const TimetableLoadError({
    required super.mode,
    required super.date,
    required super.today,
    required this.failure,
  });

  final AppFailure failure;

  @override
  List<Object?> get props => [...super.props, failure];
}

final class TimetableLoaded extends TimetableState {
  const TimetableLoaded({
    required super.mode,
    required super.date,
    required super.today,
    required this.lectures,
    this.isOffline = false,
    this.lastSyncedAt,
    this.updatingLectureId,
    this.actionFailure,
  });

  final List<Lecture> lectures;

  /// Whether [lectures] come from the cache of the device, for lack of
  /// network, and may be outdated. Always `false` for a professor.
  final bool isOffline;

  /// When the timetable was last read from the server, `null` if unknown.
  final DateTime? lastSyncedAt;

  final String? updatingLectureId;
  final AppFailure? actionFailure;

  bool get isUpdating => updatingLectureId != null;

  TimetableLoaded withUpdating(String lectureId) {
    return TimetableLoaded(
      mode: mode,
      date: date,
      today: today,
      lectures: lectures,
      isOffline: isOffline,
      lastSyncedAt: lastSyncedAt,
      updatingLectureId: lectureId,
    );
  }

  TimetableLoaded withActionFailure(AppFailure failure) {
    return TimetableLoaded(
      mode: mode,
      date: date,
      today: today,
      lectures: lectures,
      isOffline: isOffline,
      lastSyncedAt: lastSyncedAt,
      actionFailure: failure,
    );
  }

  List<TimetableDay> get days {
    final days = <TimetableDay>[];
    for (final lecture in lectures) {
      final start = lecture.startTime;
      final day = DateTime(start.year, start.month, start.day);
      if (days.isEmpty || days.last.day != day) {
        days.add((day: day, lectures: [lecture]));
      } else {
        days.last.lectures.add(lecture);
      }
    }
    return days;
  }

  @override
  List<Object?> get props => [
    ...super.props,
    lectures,
    isOffline,
    lastSyncedAt,
    updatingLectureId,
    actionFailure,
  ];
}
