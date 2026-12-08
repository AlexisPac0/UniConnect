import 'package:uniconnect/features/timetable/domain/entities/taught_course.dart';

/// The fields of a `courses/{id}` document needed to schedule lectures.
class TaughtCourseModel {
  const TaughtCourseModel({
    required this.id,
    required this.code,
    required this.name,
  });

  /// Builds a model from the [id] of the document and its [map] of fields.
  /// Other fields are ignored. Throws a [FormatException] if `code` or
  /// `name` is missing or is not a string.
  factory TaughtCourseModel.fromMap(String id, Map<String, dynamic> map) {
    final code = map['code'];
    final name = map['name'];
    if (code is! String || name is! String) {
      throw FormatException('Invalid course "$id": $map');
    }
    return TaughtCourseModel(id: id, code: code, name: name);
  }

  final String id;
  final String code;
  final String name;

  TaughtCourse toEntity() => TaughtCourse(id: id, code: code, name: name);
}
