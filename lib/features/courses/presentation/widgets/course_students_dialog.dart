import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/widgets/app_loader.dart';
import 'package:uniconnect/core/widgets/empty_state.dart';
import 'package:uniconnect/core/widgets/error_state.dart';
import 'package:uniconnect/features/courses/domain/entities/course.dart';
import 'package:uniconnect/features/courses/presentation/cubit/course_students_cubit.dart';

Future<void> showCourseStudentsDialog(BuildContext context, Course course) {
  return showDialog<void>(
    context: context,
    builder: (_) => BlocProvider(
      create: (_) => getIt<CourseStudentsCubit>(param1: course.id)..load(),
      child: _CourseStudentsDialog(course: course),
    ),
  );
}

class _CourseStudentsDialog extends StatefulWidget {
  const _CourseStudentsDialog({required this.course});

  final Course course;

  @override
  State<_CourseStudentsDialog> createState() => _CourseStudentsDialogState();
}

class _CourseStudentsDialogState extends State<_CourseStudentsDialog> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Students · ${widget.course.code}'),
      content: SizedBox(
        width: 440,
        height: 380,
        child: BlocBuilder<CourseStudentsCubit, CourseStudentsState>(
          builder: (context, state) => switch (state) {
            CourseStudentsLoading() => const SizedBox(
              height: 180,
              child: AppLoader(),
            ),
            CourseStudentsError(:final message) => SizedBox(
              height: 180,
              child: ErrorState(
                message: message,
                onRetry: () => context.read<CourseStudentsCubit>().load(),
              ),
            ),
            CourseStudentsLoaded() => _loaded(context, state),
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Done'),
        ),
      ],
    );
  }

  Widget _loaded(BuildContext context, CourseStudentsLoaded state) {
    final query = _searchController.text.trim().toLowerCase();
    final students = state.students
        .where(
          (student) =>
              student.displayName.toLowerCase().contains(query) ||
              student.email.toLowerCase().contains(query),
        )
        .toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            labelText: 'Search students by name or email',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (_) => setState(() {}),
        ),
        if (state.errorMessage case final message?) ...[
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 8),
        if (students.isEmpty)
          SizedBox(
            height: 140,
            child: EmptyState(
              icon: Icons.person_search_outlined,
              title: query.isEmpty ? 'No students found' : 'No matches',
              message: query.isEmpty
                  ? 'There are no student accounts to enrol.'
                  : 'Try a different name or email.',
            ),
          )
        else
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final student in students)
                  CheckboxListTile(
                    key: ValueKey(student.id),
                    value: state.enrolledStudentIds.contains(student.id),
                    title: Text(student.displayName),
                    subtitle: Text(student.email),
                    controlAffinity: ListTileControlAffinity.trailing,
                    secondary: state.busyStudentIds.contains(student.id)
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : null,
                    onChanged: state.busyStudentIds.contains(student.id)
                        ? null
                        : (assigned) {
                            if (assigned == null) return;
                            context.read<CourseStudentsCubit>().setAssigned(
                              student,
                              assigned,
                            );
                          },
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
