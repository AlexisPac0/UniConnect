import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/widgets/app_loader.dart';
import 'package:uniconnect/core/widgets/empty_state.dart';
import 'package:uniconnect/core/widgets/error_state.dart';
import 'package:uniconnect/features/courses/domain/entities/course.dart';
import 'package:uniconnect/features/courses/presentation/course_failure_messages.dart';
import 'package:uniconnect/features/courses/presentation/cubit/course_teachers_cubit.dart';

Future<void> showCourseTeachersDialog(BuildContext context, Course course) {
  return showDialog<void>(
    context: context,
    builder: (_) => BlocProvider(
      create: (_) =>
          getIt<CourseTeachersCubit>(param1: course.id)
            ..load(course.professorIds),
      child: _CourseTeachersDialog(course: course),
    ),
  );
}

class _CourseTeachersDialog extends StatefulWidget {
  const _CourseTeachersDialog({required this.course});

  final Course course;

  @override
  State<_CourseTeachersDialog> createState() => _CourseTeachersDialogState();
}

class _CourseTeachersDialogState extends State<_CourseTeachersDialog> {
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
      title: Text(l10n.courseTeachersTitle(widget.course.code)),
      content: SizedBox(
        width: 440,
        height: 380,
        child: BlocBuilder<CourseTeachersCubit, CourseTeachersState>(
          builder: (context, state) => switch (state) {
            CourseTeachersLoading() => const SizedBox(
              height: 180,
              child: AppLoader(),
            ),
            CourseTeachersError(:final failure) => SizedBox(
              height: 180,
              child: ErrorState(
                message: l10n.courseFailureMessage(
                  failure,
                  CourseAction.loadTeachers,
                ),
                onRetry: () => context.read<CourseTeachersCubit>().load(
                  widget.course.professorIds,
                ),
              ),
            ),
            CourseTeachersLoaded() => _loaded(context, state),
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

  Widget _loaded(BuildContext context, CourseTeachersLoaded state) {
    final l10n = context.l10n;
    final query = _searchController.text.trim().toLowerCase();
    final professors = state.professors
        .where(
          (professor) =>
              professor.displayName.toLowerCase().contains(query) ||
              professor.email.toLowerCase().contains(query),
        )
        .toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            labelText: l10n.courseTeachersSearch,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (_) => setState(() {}),
        ),
        if (state.failure case final failure?) ...[
          const SizedBox(height: 8),
          Text(
            l10n.courseFailureMessage(failure, CourseAction.updateTeachers),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 8),
        if (professors.isEmpty)
          SizedBox(
            height: 140,
            child: EmptyState(
              icon: Icons.person_search_outlined,
              title: query.isEmpty
                  ? l10n.courseTeachersEmptyTitle
                  : l10n.courseMembersNoMatchTitle,
              message: query.isEmpty
                  ? l10n.courseTeachersEmptyMessage
                  : l10n.courseMembersNoMatchMessage,
            ),
          )
        else
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final professor in professors)
                  CheckboxListTile(
                    key: ValueKey(professor.id),
                    value: state.assignedProfessorIds.contains(professor.id),
                    title: Text(professor.displayName),
                    subtitle: Text(professor.email),
                    controlAffinity: ListTileControlAffinity.trailing,
                    secondary: state.busyProfessorIds.contains(professor.id)
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : null,
                    onChanged: state.busyProfessorIds.contains(professor.id)
                        ? null
                        : (assigned) {
                            if (assigned == null) return;
                            context.read<CourseTeachersCubit>().setAssigned(
                              professor,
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
