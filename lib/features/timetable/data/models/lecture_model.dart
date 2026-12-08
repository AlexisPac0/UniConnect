import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';

/// Data representation of a [Lecture], as stored in the Firestore document
/// `lectures/{id}` (see docs/specs/firestore-data-model.md).
class LectureModel {
  const LectureModel({
    required this.id,
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.professorId,
    required this.professorName,
    required this.room,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.title,
    this.cancellationReason,
    this.previousDetails,
    this.createdAt,
    this.updatedAt,
  });

  /// Builds a model from the [id] of the document and its [map] of fields.
  ///
  /// Firestore `Timestamp`s become local [DateTime]s. `createdAt` and
  /// `updatedAt` may be missing or `null` (a server timestamp not written
  /// yet). Throws a [FormatException] if another field is missing or has the
  /// wrong type, or if the status is unknown; the repository converts it into
  /// a `Failure`.
  factory LectureModel.fromMap(String id, Map<String, dynamic> map) {
    T read<T>(String key) {
      final value = map[key];
      if (value is T) return value;
      throw FormatException('Invalid lecture "$id": bad "$key" ($value)');
    }

    return LectureModel(
      id: id,
      courseId: read<String>('courseId'),
      courseCode: read<String>('courseCode'),
      courseName: read<String>('courseName'),
      professorId: read<String>('professorId'),
      professorName: read<String>('professorName'),
      room: read<String>('room'),
      startTime: read<Timestamp>('startTime').toDate(),
      endTime: read<Timestamp>('endTime').toDate(),
      status: _parseStatus(id, map['status']),
      title: read<String?>('title'),
      cancellationReason: read<String?>('cancellationReason'),
      previousDetails: _parsePreviousDetails(id, map['previousDetails']),
      createdAt: read<Timestamp?>('createdAt')?.toDate(),
      updatedAt: read<Timestamp?>('updatedAt')?.toDate(),
    );
  }

  final String id;
  final String courseId;
  final String courseCode;
  final String courseName;
  final String professorId;
  final String professorName;
  final String room;
  final DateTime startTime;
  final DateTime endTime;
  final LectureStatus status;
  final String? title;
  final String? cancellationReason;
  final PreviousLectureDetails? previousDetails;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Fields of the document, without `id`, `createdAt` and `updatedAt`,
  /// which the data source sets. The optional fields are left out when they
  /// are `null`. The inverse of [LectureModel.fromMap].
  Map<String, dynamic> toMap() {
    final previous = previousDetails;
    return {
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      'professorId': professorId,
      'professorName': professorName,
      'title': ?title,
      'room': room,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'status': _statusName(status),
      'cancellationReason': ?cancellationReason,
      if (previous != null)
        'previousDetails': {
          'room': previous.room,
          'startTime': Timestamp.fromDate(previous.startTime),
          'endTime': Timestamp.fromDate(previous.endTime),
        },
    };
  }

  /// The stored strings are listed explicitly so that renaming a
  /// [LectureStatus] value cannot silently break the existing documents.
  static String _statusName(LectureStatus status) {
    return switch (status) {
      LectureStatus.scheduled => 'scheduled',
      LectureStatus.moved => 'moved',
      LectureStatus.cancelled => 'cancelled',
    };
  }

  /// See [_statusName].
  static LectureStatus _parseStatus(String id, Object? value) {
    return switch (value) {
      'scheduled' => LectureStatus.scheduled,
      'moved' => LectureStatus.moved,
      'cancelled' => LectureStatus.cancelled,
      _ => throw FormatException('Invalid lecture "$id": bad status ($value)'),
    };
  }

  /// `previousDetails` is `{room, startTime, endTime}`, absent or `null`.
  static PreviousLectureDetails? _parsePreviousDetails(
    String id,
    Object? value,
  ) {
    return switch (value) {
      null => null,
      {
        'room': final String room,
        'startTime': final Timestamp startTime,
        'endTime': final Timestamp endTime,
      } =>
        PreviousLectureDetails(
          room: room,
          startTime: startTime.toDate(),
          endTime: endTime.toDate(),
        ),
      _ => throw FormatException(
        'Invalid lecture "$id": bad previousDetails ($value)',
      ),
    };
  }

  Lecture toEntity() {
    return Lecture(
      id: id,
      courseId: courseId,
      courseCode: courseCode,
      courseName: courseName,
      professorId: professorId,
      professorName: professorName,
      room: room,
      startTime: startTime,
      endTime: endTime,
      status: status,
      title: title,
      cancellationReason: cancellationReason,
      previousDetails: previousDetails,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
