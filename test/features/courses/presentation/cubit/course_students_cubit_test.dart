import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/session/user_role.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/courses/domain/usecases/get_enrolled_student_ids.dart';
import 'package:uniconnect/features/courses/domain/usecases/get_students.dart';
import 'package:uniconnect/features/courses/domain/usecases/set_course_student.dart';
import 'package:uniconnect/features/courses/presentation/cubit/course_students_cubit.dart';
import 'package:uniconnect/features/profile/domain/entities/user_profile.dart';

class MockGetStudents extends Mock implements GetStudents {}

class MockGetEnrolledStudentIds extends Mock implements GetEnrolledStudentIds {}

class MockSetCourseStudent extends Mock implements SetCourseStudent {}

void main() {
  const student = UserProfile(
    id: 'student-1',
    email: 'student@example.com',
    displayName: 'Student One',
    role: UserRole.student,
  );

  late MockGetStudents getStudents;
  late MockGetEnrolledStudentIds getEnrolledStudentIds;
  late MockSetCourseStudent setCourseStudent;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const SetCourseStudentParams(
        courseId: 'course-1',
        studentId: 'student-1',
        assigned: true,
      ),
    );
  });

  setUp(() {
    getStudents = MockGetStudents();
    getEnrolledStudentIds = MockGetEnrolledStudentIds();
    setCourseStudent = MockSetCourseStudent();
  });

  CourseStudentsCubit buildCubit() => CourseStudentsCubit(
    getStudents: getStudents,
    getEnrolledStudentIds: getEnrolledStudentIds,
    setCourseStudent: setCourseStudent,
    courseId: 'course-1',
  );

  blocTest<CourseStudentsCubit, CourseStudentsState>(
    'loads student accounts and current enrolments',
    setUp: () {
      when(
        () => getStudents(any()),
      ).thenAnswer((_) async => const Success([student]));
      when(
        () => getEnrolledStudentIds('course-1'),
      ).thenAnswer((_) async => const Success(['student-1']));
    },
    build: buildCubit,
    act: (cubit) => cubit.load(),
    expect: () => [
      const CourseStudentsLoading(),
      const CourseStudentsLoaded(
        students: [student],
        enrolledStudentIds: {'student-1'},
      ),
    ],
  );

  blocTest<CourseStudentsCubit, CourseStudentsState>(
    'updates enrolment state after a successful change',
    setUp: () => when(
      () => setCourseStudent(any()),
    ).thenAnswer((_) async => const Success<void>(null)),
    build: buildCubit,
    seed: () =>
        const CourseStudentsLoaded(students: [student], enrolledStudentIds: {}),
    act: (cubit) async {
      expect(await cubit.setAssigned(student, true), isNull);
    },
    expect: () => [
      const CourseStudentsLoaded(
        students: [student],
        enrolledStudentIds: {},
        busyStudentIds: {'student-1'},
      ),
      const CourseStudentsLoaded(
        students: [student],
        enrolledStudentIds: {'student-1'},
      ),
    ],
  );

  blocTest<CourseStudentsCubit, CourseStudentsState>(
    'removes a student from the local enrolment state after success',
    setUp: () => when(
      () => setCourseStudent(any()),
    ).thenAnswer((_) async => const Success<void>(null)),
    build: buildCubit,
    seed: () => const CourseStudentsLoaded(
      students: [student],
      enrolledStudentIds: {'student-1'},
    ),
    act: (cubit) async {
      expect(await cubit.setAssigned(student, false), isNull);
    },
    expect: () => [
      const CourseStudentsLoaded(
        students: [student],
        enrolledStudentIds: {'student-1'},
        busyStudentIds: {'student-1'},
      ),
      const CourseStudentsLoaded(students: [student], enrolledStudentIds: {}),
    ],
  );

  blocTest<CourseStudentsCubit, CourseStudentsState>(
    'preserves enrolment state and exposes errors after a failed change',
    setUp: () => when(
      () => setCourseStudent(any()),
    ).thenAnswer((_) async => const Failure(PermissionFailure())),
    build: buildCubit,
    seed: () =>
        const CourseStudentsLoaded(students: [student], enrolledStudentIds: {}),
    act: (cubit) async {
      expect(
        await cubit.setAssigned(student, true),
        const PermissionFailure().message,
      );
    },
    expect: () => [
      const CourseStudentsLoaded(
        students: [student],
        enrolledStudentIds: {},
        busyStudentIds: {'student-1'},
      ),
      const CourseStudentsLoaded(
        students: [student],
        enrolledStudentIds: {},
        errorMessage: 'You are not allowed to perform this action.',
      ),
    ],
  );
}
