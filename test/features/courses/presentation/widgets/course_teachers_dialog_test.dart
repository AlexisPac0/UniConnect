import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/session/user_role.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/courses/domain/entities/course.dart';
import 'package:uniconnect/features/courses/domain/usecases/get_professors.dart';
import 'package:uniconnect/features/courses/domain/usecases/set_course_professor.dart';
import 'package:uniconnect/features/courses/presentation/cubit/course_teachers_cubit.dart';
import 'package:uniconnect/features/courses/presentation/widgets/course_teachers_dialog.dart';
import 'package:uniconnect/features/profile/domain/entities/user_profile.dart';
import 'package:uniconnect/l10n/app_localizations.dart';

class MockGetProfessors extends Mock implements GetProfessors {}

class MockSetCourseProfessor extends Mock implements SetCourseProfessor {}

void main() {
  const course = Course(
    id: 'course-1',
    name: 'Algorithms',
    code: 'ALG201',
    semester: '2026-FALL',
  );
  const professorOne = UserProfile(
    id: 'prof-1',
    email: 'one@example.com',
    displayName: 'Professor One',
    role: UserRole.professor,
  );
  const professorTwo = UserProfile(
    id: 'prof-2',
    email: 'two@example.com',
    displayName: 'Professor Two',
    role: UserRole.professor,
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

  setUp(() async {
    await getIt.reset();
    getProfessors = MockGetProfessors();
    setCourseProfessor = MockSetCourseProfessor();
    getIt.registerFactoryParam<CourseTeachersCubit, String, void>(
      (courseId, _) => CourseTeachersCubit(
        getProfessors: getProfessors,
        setCourseProfessor: setCourseProfessor,
        courseId: courseId,
      ),
    );
    when(
      () => getProfessors(any()),
    ).thenAnswer((_) async => const Success([professorOne, professorTwo]));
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
              onPressed: () => showCourseTeachersDialog(context, course),
              child: const Text('Manage teachers'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Manage teachers'));
    await tester.pumpAndSettle();
  }

  testWidgets('search matches professor names and email addresses', (
    tester,
  ) async {
    await openDialog(tester);

    expect(find.text('Professor One'), findsOneWidget);
    expect(find.text('Professor Two'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'TWO@EXAMPLE.COM');
    await tester.pump();

    expect(find.text('Professor One'), findsNothing);
    expect(find.text('Professor Two'), findsOneWidget);
  });

  testWidgets('checkbox adds a professor to the course', (tester) async {
    when(() => setCourseProfessor(any())).thenAnswer(
      (_) async => const Success(
        Course(
          id: 'course-1',
          name: 'Algorithms',
          code: 'ALG201',
          semester: '2026-FALL',
          professorIds: ['prof-1'],
        ),
      ),
    );
    await openDialog(tester);

    await tester.tap(find.text('Professor One'));
    await tester.pumpAndSettle();

    final params =
        verify(() => setCourseProfessor(captureAny())).captured.single
            as SetCourseProfessorParams;
    expect(
      (params.courseId, params.professorId, params.assigned),
      ('course-1', 'prof-1', true),
    );
    final checkbox = tester.widget<CheckboxListTile>(
      find.ancestor(
        of: find.text('Professor One'),
        matching: find.byType(CheckboxListTile),
      ),
    );
    expect(checkbox.value, isTrue);
  });
}
