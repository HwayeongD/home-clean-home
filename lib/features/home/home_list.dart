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
    this.reopenDate,
  });

  final String id;
  final Routine routine;
  final DateTime scheduledDate;
  final DateTime dueDate; // 미루면 바뀐다
  final TaskStatus status;
  final DateTime? doneOn;

  /// 완료한 뒤 주기를 바꾼 경우, 완료를 취소하면 돌아갈 예정일.
  final DateTime? reopenDate;

  /// 이력에 적는 날짜: 완료는 완료일, 건너뜀은 그 회차 예정일.
  DateTime get recordDate => doneOn ?? scheduledDate;

  RoutineTask copyWith({
    Routine? routine,
    DateTime? scheduledDate,
    DateTime? dueDate,
    TaskStatus? status,
    DateTime? doneOn,
    DateTime? reopenDate,
  }) => RoutineTask(
    id: id,
    routine: routine ?? this.routine,
    scheduledDate: scheduledDate ?? this.scheduledDate,
    dueDate: dueDate ?? this.dueDate,
    status: status ?? this.status,
    doneOn: doneOn ?? this.doneOn,
    reopenDate: reopenDate ?? this.reopenDate,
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
  // 예정일 전에 끝낸 것은 '다가오는 일'에서 빠진다(그 묶음은 완료 표시가 없다).
  final visible =
      [
        for (final t in tasks)
          if (t.status == TaskStatus.pending ||
              (t.status == TaskStatus.done &&
                  t.doneOn == today &&
                  !t.dueDate.isAfter(today)))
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

/// 상세 화면(S06)이 보여줄 루틴 하나.
class RoutineDetail {
  const RoutineDetail({
    required this.routine,
    required this.openTask,
    required this.doneToday,
    required this.history,
    required this.averageDays,
    required this.pastDoneRange,
  });

  final Routine routine;
  final RoutineTask openTask; // 다음 예정일 = openTask.dueDate
  final RoutineTask? doneToday; // 있으면 "오늘 완료했어요"
  final List<RoutineTask> history; // 완료·건너뜀, 최신순
  final int? averageDays; // 완료 2번 미만이면 null

  /// '지난 날짜로 완료'에서 고를 수 있는 범위. 고를 날짜가 없으면 null.
  final ({DateTime first, DateTime last})? pastDoneRange;
}

/// 없는(지운) 루틴이면 null.
RoutineDetail? buildRoutineDetail(
  List<RoutineTask> tasks,
  String routineId,
  DateTime now,
) {
  final today = dateOnly(now);
  final own = [
    for (final t in tasks)
      if (t.routine.id == routineId) t,
  ];
  if (own.isEmpty) return null;

  // 날짜가 같으면 나중에 만든 것이 위. (List.sort는 순서를 보장하지 않아 번호로 가른다.)
  final closed =
      [
        for (var i = 0; i < own.length; i++)
          if (own[i].status != TaskStatus.pending) (i, own[i]),
      ]..sort((a, b) {
        final byDate = b.$2.recordDate.compareTo(a.$2.recordDate);
        return byDate != 0 ? byDate : b.$1.compareTo(a.$1);
      });
  final history = [for (final (_, t) in closed) t];
  final done = [
    for (final t in history)
      if (t.status == TaskStatus.done) t.doneOn!,
  ];

  final first = done.isEmpty
      ? DateTime(today.year - 1, today.month, today.day)
      : DateTime(done.first.year, done.first.month, done.first.day + 1);
  final yesterday = DateTime(today.year, today.month, today.day - 1);
  final open = own.firstWhere((t) => t.status == TaskStatus.pending);

  return RoutineDetail(
    routine: open.routine,
    openTask: open,
    doneToday: history
        .where((t) => t.status == TaskStatus.done && t.doneOn == today)
        .firstOrNull,
    history: history,
    // 간격들의 평균 = (마지막 - 처음) / (횟수 - 1).
    averageDays: done.length < 2
        ? null
        : (overdueDays(done.last, done.first) / (done.length - 1)).round(),
    pastDoneRange: first.isAfter(yesterday)
        ? null
        : (first: first, last: yesterday),
  );
}
