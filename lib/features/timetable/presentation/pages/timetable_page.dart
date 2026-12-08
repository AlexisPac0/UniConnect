import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uniconnect/core/di/injection.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/router/app_routes.dart';
import 'package:uniconnect/core/theme/theme.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/timetable/domain/entities/lecture.dart';
import 'package:uniconnect/features/timetable/presentation/cubit/timetable_cubit.dart';
import 'package:uniconnect/features/timetable/presentation/timetable_failure_messages.dart';
import 'package:uniconnect/features/timetable/presentation/widgets/lecture_card.dart';
import 'package:uniconnect/features/timetable/presentation/widgets/lecture_formatting.dart';

/// Personal timetable of the student [studentId] (UC5). Provides its
/// [TimetableCubit] from get_it.
class TimetablePage extends StatelessWidget {
  const TimetablePage({super.key, required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TimetableCubit>(
      create: (_) => getIt<TimetableCubit>(param1: studentId)..load(),
      child: const TimetableView(),
    );
  }
}

/// UI of the timetable. Reads the [TimetableCubit] from the widget tree,
/// which makes it easy to test with a mocked cubit.
class TimetableView extends StatelessWidget {
  const TimetableView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TimetableCubit>();
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.timetableTitle),
        actions: [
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
          child: EmptyState(
            icon: Icons.event_available_outlined,
            title: state.mode == TimetableMode.day
                ? l10n.timetableEmptyDay
                : l10n.timetableEmptyWeek,
            message: l10n.timetableEmptyMessage,
          ),
        ),
      ),
      TimetableLoaded(mode: TimetableMode.day, :final lectures) =>
        RefreshIndicator(
          onRefresh: cubit.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [for (final lecture in lectures) _card(context, lecture)],
          ),
        ),
      TimetableLoaded(mode: TimetableMode.week, :final days, :final today) =>
        RefreshIndicator(
          onRefresh: cubit.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              for (final (:day, :lectures) in days) ...[
                _DayHeader(day: day, today: today),
                for (final lecture in lectures) _card(context, lecture),
              ],
            ],
          ),
        ),
    };
  }

  /// Tapping a lecture opens its details.
  Widget _card(BuildContext context, Lecture lecture) {
    return LectureCard(
      key: ValueKey(lecture.id),
      lecture: lecture,
      onTap: () => context.push(AppRoutes.lectureDetailsPath(lecture.id)),
    );
  }
}

/// Previous / next buttons around the label of the period shown.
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

/// Title of a day in the week view.
class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.today});

  final DateTime day;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.xs,
      ),
      child: Semantics(
        header: true,
        child: Text(
          context.dayLabel(day, today: today),
          style: context.textStyles.titleSmall?.copyWith(
            color: context.colors.primary,
          ),
        ),
      ),
    );
  }
}

/// Makes a non-scrollable [child] fill the screen and scroll, so that a
/// [RefreshIndicator] around it can be pulled.
class _ScrollableFill extends StatelessWidget {
  const _ScrollableFill({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(height: constraints.maxHeight, child: child),
      ),
    );
  }
}
