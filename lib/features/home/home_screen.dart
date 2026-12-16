import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:homecleanhome/features/home/home_list.dart';
import 'package:homecleanhome/features/home/home_providers.dart';
import 'package:homecleanhome/features/home/home_task_row.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';
import 'package:homecleanhome/widgets/app_filter_chip.dart';
import 'package:homecleanhome/widgets/empty_illustration.dart';
import 'package:homecleanhome/widgets/fab.dart';
import 'package:homecleanhome/widgets/progress_summary.dart';
import 'package:homecleanhome/widgets/screen_scaffold.dart';
import 'package:homecleanhome/widgets/section_header.dart';

/// S03 홈 · 오늘 할 일.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 스낵바가 이 화면의 Scaffold에 떠야 추가 버튼을 가리지 않는다.
    return const ScaffoldMessenger(child: _HomeView());
  }
}

class _HomeView extends ConsumerWidget {
  const _HomeView();

  Future<void> _addRoutine(BuildContext context) async {
    final added = await context.push<bool>('/routines/new');
    if (added == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('루틴을 추가했어요')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(homeListProvider);
    final isEmpty =
        list.overdue.isEmpty && list.today.isEmpty && list.upcoming.isEmpty;
    final noRoutine = ref.watch(homeTasksProvider.select((t) => t.isEmpty));
    final allDone = list.totalCount > 0 && list.remainingCount == 0;

    return ScreenScaffold(
      fab: Fab(onPressed: () => _addRoutine(context)),
      header: const _Header(),
      body: noRoutine
          ? const Center(
              child: SingleChildScrollView(
                child: EmptyIllustration(
                  IllustrationKind.noRoutine,
                  title: '집에 맞는 루틴부터 채워 볼까요?',
                  message: '+ 버튼으로 루틴을 추가해 보세요.',
                ),
              ),
            )
          : isEmpty && !allDone
          ? const Center(
              child: Text('지금은 할 일이 없어요', style: AppTypography.bodyRegular),
            )
          : ListView(
              // 마지막 행이 추가 버튼에 가리지 않게.
              padding: const EdgeInsets.only(bottom: AppSpacing.fab * 2),
              children: [
                if (allDone)
                  const EmptyIllustration(
                    IllustrationKind.allDone,
                    message: '푹 쉬세요.',
                  ),
                for (final (title, tasks) in [
                  ('할 때 된 일', list.overdue),
                  ('오늘', list.today),
                  ('다가오는 일', list.upcoming),
                ])
                  if (tasks.isNotEmpty) ...[
                    SectionHeader(title),
                    for (final RoutineTask t in tasks)
                      HomeTaskRow(t, key: ValueKey(t.id)),
                  ],
              ],
            ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final list = ref.watch(homeListProvider);
    final spaces = ref.watch(spacesProvider);
    final selected = ref.watch(spaceFilterProvider);
    final title = switch (list) {
      HomeList(totalCount: 0) => '오늘은 할 일이 없어요',
      HomeList(remainingCount: 0) => '오늘 할 일을 다 했어요',
      _ => '오늘 할 일 ${list.remainingCount}개 남았어요',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${today.month}월 ${today.day}일 ${'월화수목금토일'[today.weekday - 1]}요일',
          style: AppTypography.caption,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(title, style: AppTypography.display),
        if (list.totalCount > 0) ...[
          const SizedBox(height: AppSpacing.lg),
          ProgressSummary(done: list.doneCount, total: list.totalCount),
        ],
        const SizedBox(height: AppSpacing.sm),
        AppFilterChipRow(
          labels: ['전체', ...spaces],
          selectedIndex: selected == null ? 0 : spaces.indexOf(selected) + 1,
          onSelected: (i) => ref
              .read(spaceFilterProvider.notifier)
              .select(i == 0 ? null : spaces[i - 1]),
        ),
      ],
    );
  }
}
