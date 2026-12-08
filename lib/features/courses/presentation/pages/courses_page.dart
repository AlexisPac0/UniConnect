import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/courses/domain/entities/course.dart';
import 'package:uniconnect/features/courses/presentation/course_failure_messages.dart';
import 'package:uniconnect/features/courses/presentation/cubit/courses_cubit.dart';
import 'package:uniconnect/features/courses/presentation/semester_labels.dart';
import 'package:uniconnect/features/courses/presentation/widgets/course_form_dialog.dart';
import 'package:uniconnect/features/courses/presentation/widgets/course_students_dialog.dart';
import 'package:uniconnect/features/courses/presentation/widgets/course_teachers_dialog.dart';

/// Course management screen of the administrator (UC1). Provides its
/// [CoursesCubit] from get_it.
class CoursesPage extends StatelessWidget {
  const CoursesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CoursesCubit>(
      create: (_) => getIt<CoursesCubit>()..load(),
      child: const CoursesView(),
    );
  }
}

/// UI of the course management screen. Reads the [CoursesCubit] from the
/// widget tree, which makes it easy to test with a mocked cubit.
class CoursesView extends StatelessWidget {
  const CoursesView({super.key});

  void _openForm(BuildContext context, {Course? course}) {
    final cubit = context.read<CoursesCubit>();
    final l10n = context.l10n;
    showCourseFormDialog(
      context,
      course: course,
      onSubmit: (values) async {
        final failure = course == null
            ? await cubit.create(values)
            : await cubit.update(course.id, values);
        if (failure == null) return null;
        final action = course == null ? CourseAction.create : CourseAction.save;
        return l10n.courseFailureMessage(failure, action);
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Course course) async {
    final cubit = context.read<CoursesCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.coursesDeleteDialogTitle),
        content: Text(
          l10n.coursesDeleteDialogMessage(course.name, course.code),
        ),
        actions: [
          AppButton(
            label: l10n.commonCancel,
            variant: AppButtonVariant.text,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButton(
            label: l10n.coursesDeleteConfirm,
            variant: AppButtonVariant.destructive,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final failure = await cubit.delete(course);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          failure == null
              ? l10n.coursesDeleted(course.code)
              : l10n.courseFailureMessage(failure, CourseAction.delete),
        ),
      ),
    );
  }

  Future<void> _manageTeachers(BuildContext context, Course course) async {
    await showCourseTeachersDialog(context, course);
    if (context.mounted) {
      await context.read<CoursesCubit>().load();
    }
  }

  Future<void> _manageStudents(BuildContext context, Course course) async {
    await showCourseStudentsDialog(context, course);
    if (context.mounted) {
      await context.read<CoursesCubit>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.coursesTitle)),
      floatingActionButton: BlocBuilder<CoursesCubit, CoursesState>(
        builder: (context, state) => state is CoursesLoaded
            ? FloatingActionButton.extended(
                onPressed: () => _openForm(context),
                icon: const Icon(Icons.add),
                label: Text(l10n.coursesAdd),
              )
            : const SizedBox.shrink(),
      ),
      body: BlocBuilder<CoursesCubit, CoursesState>(
        builder: (context, state) {
          return switch (state) {
            CoursesLoading() => const AppLoader(),
            CoursesLoadError(:final failure) => ErrorState(
              message: l10n.courseFailureMessage(failure, CourseAction.load),
              onRetry: () => context.read<CoursesCubit>().load(),
            ),
            CoursesLoaded(courses: []) => EmptyState(
              icon: Icons.school_outlined,
              title: l10n.coursesEmptyTitle,
              message: l10n.coursesEmptyMessage,
              actionLabel: l10n.coursesAdd,
              onAction: () => _openForm(context),
            ),
            CoursesLoaded(:final courses) => ListView.builder(
              // Leaves room for the floating button below the last course.
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xxl * 2,
              ),
              itemCount: courses.length,
              itemBuilder: (context, index) {
                final course = courses[index];
                return _CourseTile(
                  course: course,
                  onEdit: () => _openForm(context, course: course),
                  onDelete: () => _confirmDelete(context, course),
                  onManageTeachers: () => _manageTeachers(context, course),
                  onManageStudents: () => _manageStudents(context, course),
                );
              },
            ),
          };
        },
      ),
    );
  }
}

class _CourseTile extends StatelessWidget {
  const _CourseTile({
    required this.course,
    required this.onEdit,
    required this.onDelete,
    required this.onManageTeachers,
    required this.onManageStudents,
  });

  final Course course;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onManageTeachers;
  final VoidCallback onManageStudents;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: const Icon(Icons.school_outlined),
        title: Text(course.name),
        subtitle: Text(
          l10n.coursesTileSubtitle(
            course.code,
            l10n.semesterLabel(course.semester),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: l10n.coursesManageTeachersTooltip(course.code),
              icon: const Icon(Icons.people_outline),
              onPressed: onManageTeachers,
            ),
            IconButton(
              tooltip: l10n.coursesManageStudentsTooltip(course.code),
              icon: const Icon(Icons.person_add_alt_1_outlined),
              onPressed: onManageStudents,
            ),
            IconButton(
              tooltip: l10n.coursesEditTooltip(course.code),
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: l10n.coursesDeleteTooltip(course.code),
              icon: Icon(Icons.delete_outline, color: context.colors.error),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
