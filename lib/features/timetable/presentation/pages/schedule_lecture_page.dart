import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/router/app_routes.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/entities/taught_course.dart';
import 'package:uniconnect/features/timetable/presentation/cubit/schedule_lecture_cubit.dart';
import 'package:uniconnect/features/timetable/presentation/timetable_failure_messages.dart';

/// "Schedule a lecture" screen of professors (SCRUM-32). Provides its
/// [ScheduleLectureCubit] from get_it and loads the professor's courses.
class ScheduleLecturePage extends StatelessWidget {
  const ScheduleLecturePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ScheduleLectureCubit>(
      create: (_) => getIt<ScheduleLectureCubit>()..load(),
      child: const ScheduleLectureView(),
    );
  }
}

/// UI of the screen. Reads the [ScheduleLectureCubit] from the widget tree,
/// which makes it easy to test with a mocked cubit.
class ScheduleLectureView extends StatelessWidget {
  const ScheduleLectureView({super.key, this.initialDate});

  /// Day selected when the form opens. Defaults to tomorrow.
  final DateTime? initialDate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.scheduleLectureTitle)),
      body: SafeArea(
        child: BlocBuilder<ScheduleLectureCubit, ScheduleLectureState>(
          builder: (context, state) {
            return switch (state) {
              ScheduleLectureLoading() => const Center(child: AppLoader()),
              ScheduleLectureLoadFailure(:final failure) => ErrorState(
                message: l10n.timetableFailureMessage(
                  failure,
                  TimetableAction.loadCourses,
                ),
                onRetry: () => context.read<ScheduleLectureCubit>().load(),
              ),
              ScheduleLectureReady(courses: []) => EmptyState(
                icon: Icons.school_outlined,
                title: l10n.scheduleLectureNoCoursesTitle,
                message: l10n.scheduleLectureNoCoursesMessage,
              ),
              final ScheduleLectureReady ready => _LectureForm(
                state: ready,
                initialDate: initialDate ?? _tomorrow(),
              ),
              ScheduleLectureSuccess(:final lecture) => _ScheduledLecture(
                lecture: lecture,
              ),
            };
          },
        ),
      ),
    );
  }

  static DateTime _tomorrow() {
    return DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 1));
  }
}

class _LectureForm extends StatefulWidget {
  const _LectureForm({required this.state, required this.initialDate});

  final ScheduleLectureReady state;
  final DateTime initialDate;

  @override
  State<_LectureForm> createState() => _LectureFormState();
}

class _LectureFormState extends State<_LectureForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _roomController = TextEditingController();

  late TaughtCourse? _course = widget.state.courses.length == 1
      ? widget.state.courses.single
      : null;
  late DateTime _date = DateUtils.dateOnly(widget.initialDate);
  TimeOfDay _start = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 9, minute: 30);

  bool get _isSubmitting => widget.state.isSubmitting;

  @override
  void dispose() {
    _titleController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  DateTime _at(TimeOfDay time) {
    return DateTime(_date.year, _date.month, _date.day, time.hour, time.minute);
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: _date.isBefore(today) ? _date : today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime({required bool start}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: start ? _start : _end,
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _start = picked;
      } else {
        _end = picked;
      }
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<ScheduleLectureCubit>().submit(
      course: _course!,
      title: _titleController.text,
      room: _roomController.text,
      startTime: _at(_start),
      endTime: _at(_end),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final l10n = context.l10n;
    final errorMessage = switch (widget.state.failure) {
      final failure? => l10n.timetableFailureMessage(
        failure,
        TimetableAction.schedule,
      ),
      null => null,
    };

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<TaughtCourse>(
              initialValue: _course,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.scheduleLectureCourseLabel,
                prefixIcon: const Icon(Icons.school_outlined),
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final course in widget.state.courses)
                  DropdownMenuItem(
                    value: course,
                    child: Text(
                      '${course.code} - ${course.name}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: _isSubmitting
                  ? null
                  : (course) => setState(() => _course = course),
              validator: (course) =>
                  course == null ? l10n.scheduleLectureCourseRequired : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _titleController,
              enabled: !_isSubmitting,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.scheduleLectureTitleLabel,
                hintText: l10n.scheduleLectureTitleHint,
                prefixIcon: const Icon(Icons.short_text),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _roomController,
              enabled: !_isSubmitting,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: l10n.lectureRoomLabel,
                hintText: l10n.scheduleLectureRoomHint,
                prefixIcon: const Icon(Icons.meeting_room_outlined),
                border: const OutlineInputBorder(),
              ),
              validator: (room) => (room == null || room.trim().isEmpty)
                  ? l10n.scheduleLectureRoomRequired
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              enabled: !_isSubmitting,
              leading: const Icon(Icons.calendar_today_outlined),
              title: Text(l10n.lectureDateLabel),
              subtitle: Text(localizations.formatFullDate(_date)),
              onTap: _pickDate,
            ),
            ListTile(
              enabled: !_isSubmitting,
              leading: const Icon(Icons.schedule_outlined),
              title: Text(l10n.scheduleLectureStartsAt),
              subtitle: Text(localizations.formatTimeOfDay(_start)),
              onTap: () => _pickTime(start: true),
            ),
            ListTile(
              enabled: !_isSubmitting,
              leading: const Icon(Icons.schedule_outlined),
              title: Text(l10n.scheduleLectureEndsAt),
              subtitle: Text(localizations.formatTimeOfDay(_end)),
              onTap: () => _pickTime(start: false),
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: context.textStyles.bodyMedium?.copyWith(
                  color: context.colors.error,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l10n.scheduleLectureSubmit,
              icon: Icons.event_available_outlined,
              isFullWidth: true,
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduledLecture extends StatelessWidget {
  const _ScheduledLecture({required this.lecture});

  final Lecture lecture;

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.professorHome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final l10n = context.l10n;
    final start = TimeOfDay.fromDateTime(lecture.startTime);
    final end = TimeOfDay.fromDateTime(lecture.endTime);
    final title = lecture.title;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: AppSizes.iconXl,
            color: context.semanticColors.success.color,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.scheduleLectureSuccessTitle,
            textAlign: TextAlign.center,
            style: context.textStyles.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${lecture.courseCode} - ${lecture.courseName}',
                  style: context.textStyles.titleMedium,
                ),
                if (title != null) Text(title),
                const SizedBox(height: AppSpacing.sm),
                Text(localizations.formatFullDate(lecture.startTime)),
                Text(
                  '${localizations.formatTimeOfDay(start)} - '
                  '${localizations.formatTimeOfDay(end)}',
                ),
                Text(lecture.room),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.scheduleLectureSuccessMessage, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l10n.scheduleLectureAnother,
            icon: Icons.add,
            isFullWidth: true,
            onPressed: () =>
                context.read<ScheduleLectureCubit>().scheduleAnother(),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.commonDone,
            variant: AppButtonVariant.outlined,
            isFullWidth: true,
            onPressed: () => _back(context),
          ),
        ],
      ),
    );
  }
}
