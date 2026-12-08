import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect/core/session/user_role.dart';
import 'package:uniconnect/features/courses/data/models/course_model.dart';
import 'package:uniconnect/features/profile/domain/entities/user_profile.dart';

/// Thrown when another course already uses the code.
class CourseCodeTakenException implements Exception {
  const CourseCodeTakenException(this.code);

  final String code;

  @override
  String toString() => 'CourseCodeTakenException: "$code" is already used';
}

/// Low-level access to the courses. Implementations may throw.
abstract interface class CourseDataSource {
  /// All the courses, sorted by name.
  Future<List<CourseModel>> getCourses();

  /// Throws a [CourseCodeTakenException] if [code] is already used.
  Future<CourseModel> createCourse({
    required String name,
    required String code,
    required String semester,
  });

  /// Throws a [CourseCodeTakenException] if another course uses the code.
  Future<CourseModel> updateCourse(CourseModel course);

  Future<void> deleteCourse(String id);

  /// All professor profiles, sorted by display name.
  Future<List<UserProfile>> getProfessors();

  /// All student profiles, sorted by display name.
  Future<List<UserProfile>> getStudents();

  /// Student ids currently enrolled in [courseId].
  Future<List<String>> getEnrolledStudentIds(String courseId);

  /// Adds or removes [professorId] from [courseId] and returns the updated
  /// course.
  Future<CourseModel> setProfessor({
    required String courseId,
    required String professorId,
    required bool assigned,
  });

  /// Creates or removes the student's enrolment for a course.
  Future<void> setStudent({
    required String courseId,
    required String studentId,
    required bool assigned,
  });
}

/// [CourseDataSource] on the Firestore collections `courses`, `enrolments`
/// and `users` (see docs/specs/firestore-data-model.md).
///
/// The code is checked with a query before writing: two administrators
/// saving the same code at the same moment could still both succeed.
class FirestoreCourseDataSource implements CourseDataSource {
  const FirestoreCourseDataSource(this._firestore);

  static const String collection = 'courses';
  static const String enrolments = 'enrolments';
  static const String users = 'users';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _courses =>
      _firestore.collection(collection);

  @override
  Future<List<CourseModel>> getCourses() async {
    final snapshot = await _courses.orderBy('name').get();
    return [
      for (final document in snapshot.docs)
        CourseModel.fromMap(document.id, document.data()),
    ];
  }

  @override
  Future<CourseModel> createCourse({
    required String name,
    required String code,
    required String semester,
  }) async {
    await _checkCodeIsFree(code);
    final now = FieldValue.serverTimestamp();
    final reference = await _courses.add({
      'code': code,
      'name': name,
      'semester': semester,
      'professorIds': <String>[],
      'studentCount': 0,
      'createdAt': now,
      'updatedAt': now,
    });
    return CourseModel(
      id: reference.id,
      name: name,
      code: code,
      semester: semester,
    );
  }

  /// Also updates the copies of the code and name kept in the enrolments of
  /// the course, in the same batch.
  @override
  Future<CourseModel> updateCourse(CourseModel course) async {
    await _checkCodeIsFree(course.code, exceptId: course.id);
    final batch = _firestore.batch()
      ..update(_courses.doc(course.id), {
        'code': course.code,
        'name': course.name,
        'semester': course.semester,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    for (final enrolment in await _enrolmentsOf(course.id)) {
      batch.update(enrolment.reference, {
        'courseCode': course.code,
        'courseName': course.name,
      });
    }
    await batch.commit();
    return course;
  }

  /// Deletes the course and its enrolments in one batch.
  @override
  Future<void> deleteCourse(String id) async {
    final batch = _firestore.batch()..delete(_courses.doc(id));
    for (final enrolment in await _enrolmentsOf(id)) {
      batch.delete(enrolment.reference);
    }
    await batch.commit();
  }

  @override
  Future<List<UserProfile>> getProfessors() async {
    final snapshot = await _firestore
        .collection(users)
        .where('role', isEqualTo: 'professor')
        .get();
    final professors =
        [
          for (final document in snapshot.docs)
            _userProfileFromMap(document.id, document.data()),
        ]..sort(
          (a, b) => a.displayName.toLowerCase().compareTo(
            b.displayName.toLowerCase(),
          ),
        );
    return professors;
  }

  @override
  Future<List<UserProfile>> getStudents() async {
    final snapshot = await _firestore
        .collection(users)
        .where('role', isEqualTo: 'student')
        .get();
    final students =
        [
          for (final document in snapshot.docs)
            _userProfileFromMap(document.id, document.data()),
        ]..sort(
          (a, b) => a.displayName.toLowerCase().compareTo(
            b.displayName.toLowerCase(),
          ),
        );
    return students;
  }

  @override
  Future<List<String>> getEnrolledStudentIds(String courseId) async {
    final snapshot = await _firestore
        .collection(enrolments)
        .where('courseId', isEqualTo: courseId)
        .get();
    return [
      for (final document in snapshot.docs)
        if (document.data()['studentId'] case final String studentId)
          studentId
        else
          throw FormatException(
            'Invalid enrolment "${document.id}": missing studentId.',
          ),
    ];
  }

  @override
  Future<CourseModel> setProfessor({
    required String courseId,
    required String professorId,
    required bool assigned,
  }) async {
    final reference = _courses.doc(courseId);
    await reference.update({
      'professorIds': assigned
          ? FieldValue.arrayUnion([professorId])
          : FieldValue.arrayRemove([professorId]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    final snapshot = await reference.get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) {
      throw StateError('Course "$courseId" no longer exists.');
    }
    return CourseModel.fromMap(snapshot.id, data);
  }

  @override
  Future<void> setStudent({
    required String courseId,
    required String studentId,
    required bool assigned,
  }) async {
    final courseReference = _courses.doc(courseId);
    final studentReference = _firestore.collection(users).doc(studentId);
    final enrolmentId = '${studentId}_$courseId';
    final enrolmentReference = _firestore
        .collection(enrolments)
        .doc(enrolmentId);

    await _firestore.runTransaction((transaction) async {
      final courseSnapshot = await transaction.get(courseReference);
      final enrolmentSnapshot = await transaction.get(enrolmentReference);
      if (!courseSnapshot.exists) {
        throw StateError('Course "$courseId" no longer exists.');
      }

      if (assigned && !enrolmentSnapshot.exists) {
        final studentSnapshot = await transaction.get(studentReference);
        final studentData = studentSnapshot.data();
        if (!studentSnapshot.exists ||
            studentData == null ||
            studentData['role'] != 'student' ||
            studentData['displayName'] is! String ||
            studentData['email'] is! String) {
          throw StateError('Student "$studentId" no longer exists.');
        }
        final courseData = courseSnapshot.data()!;
        transaction
          ..set(enrolmentReference, {
            'id': enrolmentId,
            'studentId': studentId,
            'courseId': courseId,
            'studentName': studentData['displayName'],
            'studentEmail': studentData['email'],
            'courseCode': courseData['code'],
            'courseName': courseData['name'],
            'enrolledAt': FieldValue.serverTimestamp(),
          })
          ..update(courseReference, {
            'studentCount': FieldValue.increment(1),
            'updatedAt': FieldValue.serverTimestamp(),
          });
      } else if (!assigned && enrolmentSnapshot.exists) {
        final courseData = courseSnapshot.data()!;
        final studentCount = courseData['studentCount'];
        if (studentCount is! int) {
          throw FormatException('Invalid studentCount for course "$courseId".');
        }
        transaction
          ..delete(enrolmentReference)
          ..update(courseReference, {
            'studentCount': studentCount > 0 ? studentCount - 1 : 0,
            'updatedAt': FieldValue.serverTimestamp(),
          });
      }
    });
  }

  Future<void> _checkCodeIsFree(String code, {String? exceptId}) async {
    final snapshot = await _courses
        .where('code', isEqualTo: code)
        .limit(2)
        .get();
    if (snapshot.docs.any((document) => document.id != exceptId)) {
      throw CourseCodeTakenException(code);
    }
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _enrolmentsOf(
    String courseId,
  ) async {
    final snapshot = await _firestore
        .collection(enrolments)
        .where('courseId', isEqualTo: courseId)
        .get();
    return snapshot.docs;
  }

  UserProfile _userProfileFromMap(String id, Map<String, dynamic> map) {
    final role = switch (map['role']) {
      'student' => UserRole.student,
      'professor' => UserRole.professor,
      'admin' => UserRole.admin,
      _ => throw FormatException('Invalid user role for "$id".'),
    };
    final email = map['email'];
    final displayName = map['displayName'];
    final studentNumber = map['studentNumber'];
    final department = map['department'];
    if (email is! String ||
        displayName is! String ||
        studentNumber is! String? ||
        department is! String?) {
      throw FormatException('Invalid user profile "$id": $map');
    }

    return UserProfile(
      id: id,
      email: email,
      displayName: displayName,
      role: role,
      studentNumber: studentNumber,
      department: department,
    );
  }
}
