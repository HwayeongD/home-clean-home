// 홈 화면이 보여줄 모양(묶음과 개수). 순수 Dart.
import 'package:homecleanhome/features/routine/schedule.dart';

enum RoutineCategory { cleaning, supply, plant, etc }

enum TaskStatus { pending, done, skipped }

class Routine {
  const Routine({
    required this.id,
    required this.title,
    required this.space,
    required this.category,
    required this.ruleType,
    this.ruleInterval = 1,
    required this.startDate,
    required this.notifyTime,
    this.notifyEnabled = true,
    this.notifyAdvanceDays = 0,
    this.memo,
    this.purchaseUrl,
  });

  final String id;
  final String title;
  final String space;
  final RoutineCategory category;
  final RuleType ruleType;
  final int ruleInterval;
  final DateTime startDate;
  final Duration notifyTime; // 자정부터
  final bool notifyEnabled;
  final int notifyAdvanceDays; // 미리 알림: 0(당일)·1·3일 전
  final String? memo;
  final String? purchaseUrl; // 소모품만
}

/// 루틴의 한 회차 (docs/06 routine_tasks).
class RoutineTask {
  const RoutineTask({
    required this.id,
    required this.routine,
    required this.scheduledDate,
    required this.dueDate,
    this.status = TaskStatus.pending,
    this.doneOn,
  });

  final String id;
  final Routine routine;
  final DateTime scheduledDate;
  final DateTime dueDate; // 미루면 바뀐다
  final TaskStatus status;
  final DateTime? doneOn;

  RoutineTask copyWith({
    DateTime? dueDate,
    TaskStatus? status,
    DateTime? doneOn,
  }) => RoutineTask(
    id: id,
    routine: routine,
    scheduledDate: scheduledDate,
    dueDate: dueDate ?? this.dueDate,
    status: status ?? this.status,
    doneOn: doneOn ?? this.doneOn,
  );
}

class HomeList {
  const HomeList({
    required this.overdue,
    required this.today,
    required this.upcoming,
    required this.doneCount,
    required this.totalCount,
  });

  final List<RoutineTask> overdue;
  final List<RoutineTask> today;
  final List<RoutineTask> upcoming; // 내일부터 7일

  /// 개수는 공간 필터와 상관없이 집 전체의 "할 때 된 일 + 오늘".
  final int doneCount;
  final int totalCount;

  int get remainingCount => totalCount - doneCount;
}

/// [space]가 null이면 전체.
HomeList buildHomeList(List<RoutineTask> tasks, DateTime now, {String? space}) {
  final today = dateOnly(now);
  final lastUpcoming = DateTime(today.year, today.month, today.day + 7);
  // 열린 태스크와 오늘 끝낸 태스크만 보인다(끝낸 것은 있던 묶음에 남는다).
  final visible =
      [
        for (final t in tasks)
          if (t.status == TaskStatus.pending ||
              (t.status == TaskStatus.done && t.doneOn == today))
            t,
      ]..sort((a, b) {
        final byDate = a.dueDate.compareTo(b.dueDate);
        return byDate != 0
            ? byDate
            : a.routine.notifyTime.compareTo(b.routine.notifyTime);
      });
  final current = [
    for (final t in visible)
      if (!t.dueDate.isAfter(today)) t,
  ];
  bool inSpace(RoutineTask t) => space == null || t.routine.space == space;

  return HomeList(
    overdue: [
      for (final t in current)
        if (t.dueDate.isBefore(today) && inSpace(t)) t,
    ],
    today: [
      for (final t in current)
        if (t.dueDate == today && inSpace(t)) t,
    ],
    upcoming: [
      for (final t in visible)
        if (t.dueDate.isAfter(today) &&
            !t.dueDate.isAfter(lastUpcoming) &&
            inSpace(t))
          t,
    ],
    doneCount: current.where((t) => t.status == TaskStatus.done).length,
    totalCount: current.length,
  );
}
