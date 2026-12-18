import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:timetable_view_core/timetable_view_core.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/router/app_routes.dart';
import 'package:uniconnect/core/session/user_role.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:uniconnect/features/timetable/presentation/cubit/timetable_cubit.dart';
import 'package:uniconnect/features/timetable/presentation/timetable_failure_messages.dart';
import 'package:uniconnect/features/timetable/presentation/widgets/lecture_card.dart';
import 'package:uniconnect/features/timetable/presentation/widgets/lecture_formatting.dart';
import 'package:uniconnect/features/timetable/presentation/widgets/lecture_status_badge.dart';
import 'package:uniconnect/features/timetable/presentation/widgets/lecture_timetable_entry.dart';
import 'package:uniconnect/features/timetable/presentation/widgets/offline_banner.dart';

/// Provides the signed-in user's timetable cubit from get_it, and the
/// registered timetable views.
class TimetablePage extends StatelessWidget {
  const TimetablePage({
    super.key,
    required this.studentId,
    this.role = UserRole.student,
  });

  const TimetablePage.forUser({
    super.key,
    required String userId,
    required this.role,
  }) : studentId = userId;

  final String studentId;
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TimetableCubit>(
      create: (_) =>
          getIt<TimetableCubit>(param1: studentId, param2: role)..load(),
      child: TimetableView(role: role, layouts: getIt<TimetableLayouts>()),
    );
  }
}

/// UI of the timetable. Reads the [TimetableCubit] from the widget tree,
/// which makes it easy to test with a mocked cubit.
///
/// The lectures are drawn by the [TimetableLayout] the user picks among
/// [layouts] (the first one by default). This screen only knows the
/// `timetable_view_core` interface: it gives each view the lecture cards and
/// the actions of the user through a [TimetableLayoutDelegate].
class TimetableView extends StatefulWidget {
  const TimetableView({
    super.key,
    this.role = UserRole.student,
    required this.layouts,
  });

  final UserRole role;

  /// The views registered in `core/di/injection.dart`.
  final TimetableLayouts layouts;

  @override
  State<TimetableView> createState() => _TimetableViewState();
}

class _TimetableViewState extends State<TimetableView> {
  late TimetableLayout _layout = widget.layouts.defaultLayout;

  UserRole get role => widget.role;

  @override
  void didUpdateWidget(TimetableView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _layout = widget.layouts.byId(_layout.id);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TimetableCubit>();
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.timetableTitle),
        actions: [
          if (widget.layouts.all.length > 1)
            _LayoutPicker(
              layouts: widget.layouts,
              selected: _layout,
              onSelected: (layout) => setState(() => _layout = layout),
            ),
          IconButton(
            tooltip: l10n.timetableToday,
            icon: const Icon(Icons.today_outlined),
            onPressed: cubit.goToToday,
          ),
        ],
      ),
      body: BlocBuilder<TimetableCubit, TimetableState>(
        builder: (context, state) {
          return Column(
            children: [
              if (state case TimetableLoaded(
                isOffline: true,
                :final lastSyncedAt,
              ))
                OfflineBanner(lastSyncedAt: lastSyncedAt),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  0,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<TimetableMode>(
                    segments: [
                      ButtonSegment(
                        value: TimetableMode.day,
                        label: Text(l10n.timetableDay),
                        icon: const Icon(Icons.view_day_outlined),
                      ),
                      ButtonSegment(
                        value: TimetableMode.week,
                        label: Text(l10n.timetableWeek),
                        icon: const Icon(Icons.view_week_outlined),
                      ),
                    ],
                    selected: {state.mode},
                    showSelectedIcon: false,
                    onSelectionChanged: (modes) => cubit.setMode(modes.single),
                  ),
                ),
              ),
              _PeriodNavigator(state: state),
              const Divider(height: 1),
              Expanded(child: _content(context, state)),
            ],
          );
        },
      ),
    );
  }

  Widget _content(BuildContext context, TimetableState state) {
    final cubit = context.read<TimetableCubit>();
    final l10n = context.l10n;
    return switch (state) {
      TimetableLoading() => const AppLoader(),
      TimetableLoadError(:final failure) => ErrorState(
        message: l10n.timetableFailureMessage(
          failure,
          TimetableAction.loadTimetable,
        ),
        onRetry: cubit.load,
      ),
      TimetableLoaded(lectures: []) => RefreshIndicator(
        onRefresh: cubit.refresh,
        child: _ScrollableFill(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (state.actionFailure case final failure?)
                _ActionError(failure: failure),
              EmptyState(
                icon: Icons.event_available_outlined,
                title: role == UserRole.professor
                    ? 'No lectures scheduled'
                    : state.mode == TimetableMode.day
                    ? l10n.timetableEmptyDay
                    : l10n.timetableEmptyWeek,
                message: role == UserRole.professor
                    ? 'Schedule a lecture to add it to the timetable.'
                    : l10n.timetableEmptyMessage,
                actionLabel: role == UserRole.professor
                    ? 'Schedule a lecture'
                    : null,
                onAction: role == UserRole.professor
                    ? () => context.push(AppRoutes.scheduleLecture)
                    : null,
              ),
            ],
          ),
        ),
      ),
      TimetableLoaded() => RefreshIndicator(
        onRefresh: cubit.refresh,
        child: _layout.build(
          context,
          state.toLayoutData(),
          _LectureLayoutDelegate(
            state: state,
            buildCard: (context, lecture) => _card(context, lecture, state),
          ),
        ),
      ),
    };
  }

  Widget _card(BuildContext context, Lecture lecture, TimetableLoaded state) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LectureCard(
            key: ValueKey(lecture.id),
            lecture: lecture,
            onTap: () => context.push(AppRoutes.lectureDetailsPath(lecture.id)),
          ),
          if (lecture.isMoved) ...[
            Text(
              context.l10n.lectureMovedTitle,
              style: TextStyle(color: context.colors.primary),
            ),
            if (lecture.previousDetails case final previous?) ...[
              Text(
                context.l10n.lectureMovedPrevious(
                  context.fullDate(previous.startTime),
                ),
              ),
              Text(
                context.l10n.lectureMovedPreviousTimeAndRoom(
                  context.timeRange(previous.startTime, previous.endTime),
                  previous.room,
                ),
              ),
            ] else
              Text(context.l10n.lectureMovedUnknown),
          ],
          if (lecture.isCancelled) ...[
            Text(
              context.l10n.lectureCancelledTitle,
              style: TextStyle(color: context.colors.error),
            ),
            Text(
              lecture.cancellationReason ??
                  context.l10n.lectureCancelledNoReason,
            ),
          ],
          if (role == UserRole.professor &&
              lecture.status != LectureStatus.cancelled)
            Wrap(
              children: [
                TextButton(
                  onPressed: state.isUpdating
                      ? null
                      : () => _move(context, lecture),
                  child: Text(
                    state.updatingLectureId == lecture.id
                        ? 'Saving...'
                        : 'Move / edit',
                  ),
                ),
                TextButton(
                  onPressed: state.isUpdating
                      ? null
                      : () => _cancel(context, lecture),
                  child: const Text('Cancel lecture'),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _move(BuildContext context, Lecture lecture) async {
    final cubit = context.read<TimetableCubit>();
    var room = lecture.room;
    var date = DateUtils.dateOnly(lecture.startTime);
    var start = TimeOfDay.fromDateTime(lecture.startTime);
    var end = TimeOfDay.fromDateTime(lecture.endTime);
    var saving = false;
    AppFailure? failure;

    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) {
          final localizations = MaterialLocalizations.of(context);
          DateTime dateAt(TimeOfDay time) =>
              DateTime(date.year, date.month, date.day, time.hour, time.minute);
          Future<void> pickDate() async {
            final picked = await showDatePicker(
              context: context,
              initialDate: date,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (picked != null) setDialogState(() => date = picked);
          }

          Future<void> pickTime(bool isStart) async {
            final picked = await showTimePicker(
              context: context,
              initialTime: isStart ? start : end,
            );
            if (picked != null) {
              setDialogState(() => isStart ? start = picked : end = picked);
            }
          }

          return AlertDialog(
            title: const Text('Move / edit lecture'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: room,
                    onChanged: (value) => room = value,
                    decoration: const InputDecoration(labelText: 'Room'),
                  ),
                  for (final item in [
                    ('Date', localizations.formatFullDate(date), pickDate),
                    (
                      'Starts at',
                      localizations.formatTimeOfDay(start),
                      () => pickTime(true),
                    ),
                    (
                      'Ends at',
                      localizations.formatTimeOfDay(end),
                      () => pickTime(false),
                    ),
                  ])
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(item.$1),
                      subtitle: Text(item.$2),
                      onTap: item.$3,
                    ),
                  if (failure case final value?) _ActionError(failure: value),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(context),
                child: const Text('Back'),
              ),
              FilledButton(
                onPressed: saving
                    ? null
                    : () async {
                        setDialogState(() {
                          saving = true;
                          failure = null;
                        });
                        final result = await cubit.move(
                          lecture: lecture,
                          room: room,
                          startTime: dateAt(start),
                          endTime: dateAt(end),
                        );
                        if (!context.mounted) return;
                        if (result) {
                          Navigator.pop(context, true);
                        } else {
                          final state = cubit.state;
                          setDialogState(() {
                            saving = false;
                            failure = state is TimetableLoaded
                                ? state.actionFailure
                                : null;
                          });
                        }
                      },
                child: saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Lecture updated.')));
    }
  }

  Future<void> _cancel(BuildContext context, Lecture lecture) async {
    final cubit = context.read<TimetableCubit>();
    var reason = '';
    var saving = false;
    AppFailure? failure;
    final cancelled = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Cancel lecture?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                onChanged: (value) => reason = value,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Reason (optional)',
                ),
              ),
              if (failure case final value?) _ActionError(failure: value),
            ],
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Keep lecture'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      setDialogState(() {
                        saving = true;
                        failure = null;
                      });
                      final result = await cubit.cancel(
                        lecture: lecture,
                        reason: reason,
                      );
                      if (!context.mounted) return;
                      if (result) {
                        Navigator.pop(dialogContext, true);
                      } else {
                        final state = cubit.state;
                        setDialogState(() {
                          saving = false;
                          failure = state is TimetableLoaded
                              ? state.actionFailure
                              : null;
                        });
                      }
                    },
              child: saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Cancel lecture'),
            ),
          ],
        ),
      ),
    );
    if (cancelled == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Lecture cancelled.')));
    }
  }
}

class _ActionError extends StatelessWidget {
  const _ActionError({required this.failure});

  final AppFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final message = switch (failure) {
      MissingRoomFailure() => l10n.scheduleLectureRoomRequired,
      LectureEndsBeforeStartFailure() =>
        l10n.scheduleLectureErrorEndBeforeStart,
      InvalidLectureFailure(:final message) => message,
      LectureNotFoundFailure() => l10n.lectureErrorNotFound,
      NotCourseProfessorFailure() => l10n.scheduleLectureErrorNotProfessor,
      _ => l10n.failureMessage(
        failure,
        unexpected: 'Could not update the lecture. Please try again.',
      ),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(message, style: TextStyle(color: context.colors.error)),
    );
  }
}

class _PeriodNavigator extends StatelessWidget {
  const _PeriodNavigator({required this.state});

  final TimetableState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TimetableCubit>();
    final l10n = context.l10n;
    final isDay = state.mode == TimetableMode.day;
    final range = state.range;
    final label = isDay
        ? context.dayLabel(state.date, today: state.today)
        : context.periodLabel(range.start, range.end);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        children: [
          IconButton(
            tooltip: isDay
                ? l10n.timetablePreviousDay
                : l10n.timetablePreviousWeek,
            icon: const Icon(Icons.chevron_left),
            onPressed: cubit.previous,
          ),
          Expanded(
            child: Text(
              label,
              style: context.textStyles.titleMedium,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            tooltip: isDay ? l10n.timetableNextDay : l10n.timetableNextWeek,
            icon: const Icon(Icons.chevron_right),
            onPressed: cubit.next,
          ),
        ],
      ),
    );
  }
}

/// The button of the app bar to pick a timetable view.
class _LayoutPicker extends StatelessWidget {
  const _LayoutPicker({
    required this.layouts,
    required this.selected,
    required this.onSelected,
  });

  final TimetableLayouts layouts;
  final TimetableLayout selected;
  final ValueChanged<TimetableLayout> onSelected;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return PopupMenuButton<String>(
      tooltip: context.l10n.timetableChangeView,
      icon: Icon(selected.icon),
      initialValue: selected.id,
      onSelected: (id) => onSelected(layouts.byId(id)),
      itemBuilder: (context) => [
        for (final layout in layouts.all)
          PopupMenuItem<String>(
            value: layout.id,
            child: Semantics(
              selected: layout.id == selected.id,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(layout.icon),
                  const SizedBox(width: AppSpacing.md),
                  Text(layout.label.resolve(locale)),
                  if (layout.id == selected.id) ...[
                    const SizedBox(width: AppSpacing.md),
                    Icon(Icons.check, color: context.colors.primary),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// What the timetable views get from the app: the lecture cards with the
/// actions of the user, the texts and the navigation to a lecture.
class _LectureLayoutDelegate implements TimetableLayoutDelegate {
  _LectureLayoutDelegate({required this.state, required this.buildCard});

  final TimetableLoaded state;
  final Widget Function(BuildContext context, Lecture lecture) buildCard;

  late final Map<String, Lecture> _lectures = {
    for (final lecture in state.lectures) lecture.id: lecture,
  };

  @override
  Widget buildEntry(BuildContext context, TimetableEntry entry) {
    return buildCard(context, _lectures[entry.id]!);
  }

  @override
  Widget? buildBanner(BuildContext context) {
    return switch (state.actionFailure) {
      final failure? => _ActionError(failure: failure),
      null => null,
    };
  }

  @override
  String dayLabel(BuildContext context, DateTime day) {
    return context.dayLabel(day, today: state.today);
  }

  @override
  String timeRangeLabel(BuildContext context, DateTime start, DateTime end) {
    return context.timeRange(start, end);
  }

  @override
  String statusLabel(BuildContext context, TimetableEntryStatus status) {
    return context.l10n.lectureStatusLabel(status.lectureStatus);
  }

  @override
  void openEntry(BuildContext context, TimetableEntry entry) {
    context.push(AppRoutes.lectureDetailsPath(entry.id));
  }
}

class _ScrollableFill extends StatelessWidget {
  const _ScrollableFill({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: child,
        ),
      ),
    );
  }
}
