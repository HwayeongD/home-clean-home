import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:homecleanhome/features/home/home_list.dart';
import 'package:homecleanhome/features/home/home_providers.dart';
import 'package:homecleanhome/features/home/home_task_row.dart';
import 'package:homecleanhome/features/routine/schedule.dart';
import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';
import 'package:homecleanhome/widgets/app_filter_chip.dart';
import 'package:homecleanhome/widgets/dday_badge.dart';
import 'package:homecleanhome/widgets/empty_illustration.dart';
import 'package:homecleanhome/widgets/fab.dart';
import 'package:homecleanhome/widgets/screen_scaffold.dart';
import 'package:homecleanhome/widgets/section_header.dart';
import 'package:homecleanhome/widgets/segmented_control.dart';

// 0은 전체, 그 뒤는 RoutineCategory 순서.
const _categoryLabels = ['전체', '청소', '소모품', '식물', '기타'];

/// S04 루틴 목록.
class RoutineListScreen extends StatelessWidget {
  const RoutineListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 스낵바가 이 화면의 Scaffold에 떠야 추가 버튼을 가리지 않는다.
    return const ScaffoldMessenger(child: _ListView());
  }
}

class _ListView extends ConsumerStatefulWidget {
  const _ListView();

  @override
  ConsumerState<_ListView> createState() => _ListViewState();
}

class _ListViewState extends ConsumerState<_ListView> {
  // 홈의 공간 선택과 따로 움직인다. 탭을 옮겨도 화면이 살아 있어 유지된다.
  int _category = 0;
  String? _space;

  Future<void> _addRoutine() async {
    final added = await context.push<bool>('/routines/new');
    if (added == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('루틴을 추가했어요')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final spaces = ref.watch(spacesProvider);
    // 루틴마다 열린 태스크는 1개라, 열린 태스크 목록이 곧 루틴 목록이다.
    final all = [
      for (final t in ref.watch(homeTasksProvider))
        if (t.status == TaskStatus.pending) t,
    ];
    final shown =
        [
          for (final t in all)
            if ((_category == 0 || t.routine.category.index == _category - 1) &&
                (_space == null || t.routine.space == _space))
              t,
        ]..sort((a, b) {
          final byDate = a.dueDate.compareTo(b.dueDate);
          return byDate != 0
              ? byDate
              : a.routine.title.compareTo(b.routine.title);
        });

    return ScreenScaffold(
      fab: Fab(onPressed: _addRoutine),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            all.isEmpty ? '아직 루틴이 없어요' : '루틴 ${all.length}개를 관리하고 있어요',
            style: AppTypography.display,
          ),
          const SizedBox(height: AppSpacing.lg),
          // 5칸이라 글자가 더 커지면 '소모품'이 잘린다.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.2,
            child: SegmentedControl(
              labels: _categoryLabels,
              selectedIndex: _category,
              onChanged: (i) => setState(() => _category = i),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppFilterChipRow(
            labels: ['전체', ...spaces],
            selectedIndex: _space == null ? 0 : spaces.indexOf(_space!) + 1,
            onSelected: (i) =>
                setState(() => _space = i == 0 ? null : spaces[i - 1]),
          ),
        ],
      ),
      body: all.isEmpty
          ? const Center(
              child: SingleChildScrollView(
                child: EmptyIllustration(
                  IllustrationKind.noRoutine,
                  title: '집에 맞는 루틴부터 채워 볼까요?',
                  message: '+ 버튼으로 루틴을 추가해 보세요.',
                ),
              ),
            )
          : shown.isEmpty
          ? const Center(
              child: Text('조건에 맞는 루틴이 없어요', style: AppTypography.bodyRegular),
            )
          : ListView(
              // 마지막 행이 추가 버튼에 가리지 않게.
              padding: const EdgeInsets.only(bottom: AppSpacing.fab * 2),
              children: [
                for (final space in spaces)
                  if (shown.any((t) => t.routine.space == space)) ...[
                    SectionHeader(space),
                    for (final t in shown)
                      if (t.routine.space == space)
                        _Row(t, today, key: ValueKey(t.routine.id)),
                  ],
              ],
            ),
    );
  }
}

/// 보고 들어가기만 하는 줄(체크·밀기 없음).
class _Row extends StatelessWidget {
  const _Row(this.task, this.today, {super.key});

  final RoutineTask task;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final routine = task.routine;
    final late = overdueDays(task.dueDate, today);
    final left = overdueDays(today, task.dueDate);
    final due = late > 0
        ? Text(
            '$late일 지났어요',
            style: AppTypography.caption
                .copyWith(color: AppColors.danger)
                .weight(FontWeight.w700),
          )
        : DdayBadge(left == 0 ? '오늘' : 'D-$left');
    // 글자가 크면 오른쪽 정보를 제목 아래로 내린다(RoutineRow와 같은 기준).
    final isLargeText = MediaQuery.textScalerOf(context).scale(1) > 1.5;

    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push('/routines/${routine.id}'),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: AppSpacing.rowPaddingV,
          ),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.surfaceMuted)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(routine.title, style: AppTypography.body),
                    Text(ruleLabel(routine), style: AppTypography.caption),
                    // 배지만 Row로 감싼다(줄 폭만큼 늘어남 방지). 글자는 감싸면 줄바꿈이 안 된다.
                    if (isLargeText)
                      late > 0
                          ? due
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [due],
                            ),
                  ],
                ),
              ),
              if (!isLargeText) due,
            ],
          ),
        ),
      ),
    );
  }
}
