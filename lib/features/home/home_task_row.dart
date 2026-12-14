import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:homecleanhome/features/home/home_list.dart';
import 'package:homecleanhome/features/home/home_providers.dart';
import 'package:homecleanhome/features/routine/schedule.dart';
import 'package:homecleanhome/widgets/check_circle.dart';
import 'package:homecleanhome/widgets/dday_badge.dart';
import 'package:homecleanhome/widgets/outline_pill_button.dart';
import 'package:homecleanhome/widgets/routine_row.dart';

/// 상세·등록 화면이 생기기 전까지의 안내.
void showComingSoon(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text('준비 중이에요')));
}

/// 홈 목록의 한 줄. 다가오는 일은 보기만, 끝낸 일은 밀 수 없다.
class HomeTaskRow extends ConsumerWidget {
  const HomeTaskRow(this.task, {required super.key});

  final RoutineTask task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final routine = task.routine;
    final meta = '${routine.space} · ${_ruleLabel(routine)}';
    final tasks = ref.read(homeTasksProvider.notifier);

    if (task.dueDate.isAfter(today)) {
      return RoutineRow(
        title: routine.title,
        meta: meta,
        leading: DdayBadge('D-${overdueDays(today, task.dueDate)}'),
        trailing:
            routine.category == RoutineCategory.supply
                ? OutlinePillButton(
                  label: '제품 보기',
                  onPressed: () => showComingSoon(context),
                )
                : null,
        onTap: () => showComingSoon(context),
      );
    }

    final isDone = task.status == TaskStatus.done;
    final late = overdueDays(task.dueDate, today);

    void swipe(void Function() Function(String id) action, String message) {
      // 행이 옮겨가면 이 context는 사라지므로 messenger를 먼저 잡는다.
      final messenger = ScaffoldMessenger.of(context);
      final undo = action(task.id);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            action: SnackBarAction(label: '되돌리기', onPressed: undo),
          ),
        );
    }

    return RoutineRow(
      // 밀기(Dismissible)에 필요한 키.
      key: ValueKey('row-${task.id}'),
      title: routine.title,
      meta: meta,
      state:
          isDone
              ? CheckState.done
              : late > 0
              ? CheckState.overdue
              : CheckState.todo,
      trailingText:
          isDone
              ? null
              : late > 0
              ? '$late일 지났어요'
              : routine.notifyEnabled
              ? _timeLabel(routine.notifyTime)
              : null,
      onCheck: () => tasks.toggleDone(task.id),
      onTap: () => showComingSoon(context),
      onPostpone: isDone ? null : () => swipe(tasks.postpone, '내일로 미뤘어요'),
      onSkip: isDone ? null : () => swipe(tasks.skip, '건너뛰었어요'),
    );
  }
}

String _ruleLabel(Routine routine) => switch (routine.ruleType) {
  RuleType.daily => '매일',
  RuleType.weekly => '매주',
  RuleType.everyNDays => '${routine.ruleInterval}일마다',
  RuleType.everyNWeeks => '${routine.ruleInterval}주마다',
  RuleType.everyNMonths => '${routine.ruleInterval}개월마다',
};

String _timeLabel(Duration time) {
  final hour = time.inHours;
  final minute = (time.inMinutes % 60).toString().padLeft(2, '0');
  return '${hour < 12 ? '오전' : '오후'} ${(hour + 11) % 12 + 1}:$minute';
}
