import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/session/user_role.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/courses/domain/entities/course.dart';
import 'package:uniconnect/features/courses/domain/usecases/get_enrolled_student_ids.dart';
import 'package:uniconnect/features/courses/domain/usecases/get_students.dart';
import 'package:uniconnect/features/courses/domain/usecases/set_course_student.dart';
import 'package:uniconnect/features/courses/presentation/cubit/course_students_cubit.dart';
import 'package:uniconnect/features/courses/presentation/widgets/course_students_dialog.dart';
import 'package:uniconnect/features/profile/domain/entities/user_profile.dart';
import 'package:uniconnect/l10n/app_localizations.dart';

class MockGetStudents extends Mock implements GetStudents {}

class MockGetEnrolledStudentIds extends Mock implements GetEnrolledStudentIds {}

class MockSetCourseStudent extends Mock implements SetCourseStudent {}

void main() {
  const course = Course(
    id: 'course-1',
    name: 'Algorithms',
    code: 'ALG201',
    semester: '2026-FALL',
  );
  const studentOne = UserProfile(
    id: 'student-1',
    email: 'one@example.com',
    displayName: 'Student One',
    role: UserRole.student,
  );
  const studentTwo = UserProfile(
    id: 'student-2',
    email: 'two@example.com',
    displayName: 'Student Two',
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

  setUp(() async {
    await getIt.reset();
    getStudents = MockGetStudents();
    getEnrolledStudentIds = MockGetEnrolledStudentIds();
    setCourseStudent = MockSetCourseStudent();
    getIt.registerFactoryParam<CourseStudentsCubit, String, void>(
      (courseId, _) => CourseStudentsCubit(
        getStudents: getStudents,
        getEnrolledStudentIds: getEnrolledStudentIds,
        setCourseStudent: setCourseStudent,
        courseId: courseId,
      ),
    );
    when(
      () => getStudents(any()),
    ).thenAnswer((_) async => const Success([studentOne, studentTwo]));
    when(
      () => getEnrolledStudentIds('course-1'),
    ).thenAnswer((_) async => const Success(<String>[]));
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> openDialog(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showCourseStudentsDialog(context, course),
              child: const Text('Manage students'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Manage students'));
    await tester.pumpAndSettle();
  }

  testWidgets('search matches student names and email addresses', (
    tester,
  ) async {
    await openDialog(tester);

    expect(find.text('Student One'), findsOneWidget);
    expect(find.text('Student Two'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'TWO@EXAMPLE.COM');
    await tester.pump();

    expect(find.text('Student One'), findsNothing);
    expect(find.text('Student Two'), findsOneWidget);
  });

  testWidgets('checkbox enrols a student in the course', (tester) async {
    when(
      () => setCourseStudent(any()),
    ).thenAnswer((_) async => const Success<void>(null));
    await openDialog(tester);

    await tester.tap(find.text('Student One'));
    await tester.pumpAndSettle();

    final params =
        verify(() => setCourseStudent(captureAny())).captured.single
            as SetCourseStudentParams;
    expect(
      (params.courseId, params.studentId, params.assigned),
      ('course-1', 'student-1', true),
    );
    final checkbox = tester.widget<CheckboxListTile>(
      find.ancestor(
        of: find.text('Student One'),
        matching: find.byType(CheckboxListTile),
      ),
    );
    expect(checkbox.value, isTrue);
  });
}
