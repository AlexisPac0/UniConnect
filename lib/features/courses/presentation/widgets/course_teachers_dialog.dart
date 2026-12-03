import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/widgets/app_loader.dart';
import 'package:uniconnect/core/widgets/empty_state.dart';
import 'package:uniconnect/core/widgets/error_state.dart';
import 'package:uniconnect/features/courses/domain/entities/course.dart';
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
    return AlertDialog(
      title: Text('Teachers · ${widget.course.code}'),
      content: SizedBox(
        width: 440,
        height: 380,
        child: BlocBuilder<CourseTeachersCubit, CourseTeachersState>(
          builder: (context, state) => switch (state) {
            CourseTeachersLoading() => const SizedBox(
              height: 180,
              child: AppLoader(),
            ),
            CourseTeachersError(:final message) => SizedBox(
              height: 180,
              child: ErrorState(
                message: message,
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
          child: const Text('Done'),
        ),
      ],
    );
  }

  Widget _loaded(BuildContext context, CourseTeachersLoaded state) {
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
          decoration: const InputDecoration(
            labelText: 'Search teachers by name or email',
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
        if (professors.isEmpty)
          SizedBox(
            height: 140,
            child: EmptyState(
              icon: Icons.person_search_outlined,
              title: query.isEmpty ? 'No teachers found' : 'No matches',
              message: query.isEmpty
                  ? 'There are no professor accounts to assign.'
                  : 'Try a different name or email.',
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
