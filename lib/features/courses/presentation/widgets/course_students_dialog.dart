import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/widgets/app_loader.dart';
import 'package:uniconnect/core/widgets/empty_state.dart';
import 'package:uniconnect/core/widgets/error_state.dart';
import 'package:uniconnect/features/courses/domain/entities/course.dart';
import 'package:uniconnect/features/courses/presentation/course_failure_messages.dart';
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
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.courseStudentsTitle(widget.course.code)),
      content: SizedBox(
        width: 440,
        height: 380,
        child: BlocBuilder<CourseStudentsCubit, CourseStudentsState>(
          builder: (context, state) => switch (state) {
            CourseStudentsLoading() => const SizedBox(
              height: 180,
              child: AppLoader(),
            ),
            CourseStudentsError(:final failure) => SizedBox(
              height: 180,
              child: ErrorState(
                message: l10n.courseFailureMessage(
                  failure,
                  CourseAction.loadStudents,
                ),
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
          child: Text(l10n.commonDone),
        ),
      ],
    );
  }

  Widget _loaded(BuildContext context, CourseStudentsLoaded state) {
    final l10n = context.l10n;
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
          decoration: InputDecoration(
            labelText: l10n.courseStudentsSearch,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (_) => setState(() {}),
        ),
        if (state.failure case final failure?) ...[
          const SizedBox(height: 8),
          Text(
            l10n.courseFailureMessage(failure, CourseAction.updateStudents),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 8),
        if (students.isEmpty)
          SizedBox(
            height: 140,
            child: EmptyState(
              icon: Icons.person_search_outlined,
              title: query.isEmpty
                  ? l10n.courseStudentsEmptyTitle
                  : l10n.courseMembersNoMatchTitle,
              message: query.isEmpty
                  ? l10n.courseStudentsEmptyMessage
                  : l10n.courseMembersNoMatchMessage,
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
