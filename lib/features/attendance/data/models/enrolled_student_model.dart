/// The student of an `enrolments/{id}` document
/// (see docs/specs/firestore-data-model.md).
class EnrolledStudentModel {
  const EnrolledStudentModel({
    required this.id,
    required this.name,
    required this.email,
  });

  /// Throws a [FormatException] when a field is missing or has a wrong type.
  factory EnrolledStudentModel.fromMap(
    String documentId,
    Map<String, dynamic> map,
  ) {
    if (map case {
      'studentId': final String id,
      'studentName': final String name,
      'studentEmail': final String email,
    }) {
      return EnrolledStudentModel(id: id, name: name, email: email);
    }
    throw FormatException('Invalid enrolment "$documentId"');
  }

  final String id;
  final String name;
  final String email;
}
