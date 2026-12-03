import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/session/user_role.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/courses/domain/entities/course.dart';
import 'package:uniconnect/features/courses/domain/usecases/get_professors.dart';
import 'package:uniconnect/features/courses/domain/usecases/set_course_professor.dart';
import 'package:uniconnect/features/courses/presentation/cubit/course_teachers_cubit.dart';
import 'package:uniconnect/features/profile/domain/entities/user_profile.dart';

class MockGetProfessors extends Mock implements GetProfessors {}

class MockSetCourseProfessor extends Mock implements SetCourseProfessor {}

void main() {
  const professor = UserProfile(
    id: 'prof-1',
    email: 'prof@example.com',
    displayName: 'Professor One',
    role: UserRole.professor,
  );
  const course = Course(
    id: 'course-1',
    name: 'Algorithms',
    code: 'ALG201',
    semester: '2026-FALL',
    professorIds: ['prof-1'],
  );

  late MockGetProfessors getProfessors;
  late MockSetCourseProfessor setCourseProfessor;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const SetCourseProfessorParams(
        courseId: 'course-1',
        professorId: 'prof-1',
        assigned: true,
      ),
    );
  });

  setUp(() {
    getProfessors = MockGetProfessors();
    setCourseProfessor = MockSetCourseProfessor();
  });

  CourseTeachersCubit buildCubit() => CourseTeachersCubit(
    getProfessors: getProfessors,
    setCourseProfessor: setCourseProfessor,
    courseId: 'course-1',
  );

  blocTest<CourseTeachersCubit, CourseTeachersState>(
    'loads professor accounts and current assignments',
    setUp: () => when(
      () => getProfessors(any()),
    ).thenAnswer((_) async => const Success([professor])),
    build: buildCubit,
    act: (cubit) => cubit.load(course.professorIds),
    expect: () => [
      const CourseTeachersLoading(),
      const CourseTeachersLoaded(
        professors: [professor],
        assignedProfessorIds: {'prof-1'},
      ),
    ],
  );

  blocTest<CourseTeachersCubit, CourseTeachersState>(
    'updates assignment state after a successful change',
    setUp: () {
      when(
        () => setCourseProfessor(any()),
      ).thenAnswer((_) async => const Success(course));
    },
    build: buildCubit,
    seed: () => const CourseTeachersLoaded(
      professors: [professor],
      assignedProfessorIds: {},
    ),
    act: (cubit) async {
      expect(await cubit.setAssigned(professor, true), isNull);
    },
    expect: () => [
      const CourseTeachersLoaded(
        professors: [professor],
        assignedProfessorIds: {},
        busyProfessorIds: {'prof-1'},
      ),
      const CourseTeachersLoaded(
        professors: [professor],
        assignedProfessorIds: {'prof-1'},
      ),
    ],
  );

  blocTest<CourseTeachersCubit, CourseTeachersState>(
    'keeps assignment unchanged and exposes errors after a failed change',
    setUp: () => when(
      () => setCourseProfessor(any()),
    ).thenAnswer((_) async => const Failure(PermissionFailure())),
    build: buildCubit,
    seed: () => const CourseTeachersLoaded(
      professors: [professor],
      assignedProfessorIds: {},
    ),
    act: (cubit) async {
      expect(
        await cubit.setAssigned(professor, true),
        const PermissionFailure().message,
      );
    },
    expect: () => [
      const CourseTeachersLoaded(
        professors: [professor],
        assignedProfessorIds: {},
        busyProfessorIds: {'prof-1'},
      ),
      const CourseTeachersLoaded(
        professors: [professor],
        assignedProfessorIds: {},
        errorMessage: 'You are not allowed to perform this action.',
      ),
    ],
  );
}
