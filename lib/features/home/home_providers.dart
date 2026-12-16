import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:homecleanhome/features/home/dummy_data.dart';
import 'package:homecleanhome/features/home/home_list.dart';
import 'package:homecleanhome/features/routine/schedule.dart';

// shortcut: 앱을 켠 채 자정을 넘기면 갱신되지 않음, DB 연결 때 앱 복귀 시 invalidate.
final todayProvider = Provider<DateTime>((ref) => dateOnly(DateTime.now()));

final homeTasksProvider = NotifierProvider<HomeTasks, List<RoutineTask>>(
  HomeTasks.new,
);

final spacesProvider = NotifierProvider<Spaces, List<String>>(Spaces.new);

/// 선택한 공간. null이면 전체.
final spaceFilterProvider = NotifierProvider<SpaceFilter, String?>(
  SpaceFilter.new,
);

final homeListProvider = Provider<HomeList>(
  (ref) => buildHomeList(
    ref.watch(homeTasksProvider),
    ref.watch(todayProvider),
    space: ref.watch(spaceFilterProvider),
  ),
);

final routineDetailProvider = Provider.family<RoutineDetail?, String>(
  (ref, routineId) => buildRoutineDetail(
    ref.watch(homeTasksProvider),
    routineId,
    ref.watch(todayProvider),
  ),
);

class SpaceFilter extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? space) => state = space;
}

class Spaces extends Notifier<List<String>> {
  @override
  List<String> build() => dummySpaces;

  void replace(List<String> spaces) => state = List.unmodifiable(spaces);
}

class HomeTasks extends Notifier<List<RoutineTask>> {
  @override
  List<RoutineTask> build() => dummyTasks(ref.watch(todayProvider));

  /// 체크: 오늘 완료. 이미 완료한 것이면 취소.
  void toggleDone(String id) {
    final task = _find(id);
    if (task.status == TaskStatus.done) {
      // doneOn을 비워야 해서 copyWith 대신 새로 만든다.
      _restore(
        RoutineTask(
          id: task.id,
          routine: task.routine,
          scheduledDate: task.reopenDate ?? task.scheduledDate,
          dueDate: task.reopenDate ?? task.dueDate,
        ),
      );
    } else if (task.status == TaskStatus.pending) {
      final today = ref.read(todayProvider);
      _close(
        task.copyWith(status: TaskStatus.done, doneOn: today),
        done: today,
      );
    }
  }

  /// 내일로 미루기. 돌려주는 함수를 부르면 되돌린다. 열린 태스크가 아니면 아무것도 안 한다.
  void Function() postpone(String id) {
    final task = _find(id);
    if (task.status != TaskStatus.pending) return () {};
    state = [
      for (final t in state)
        t.id == id
            ? t.copyWith(
                dueDate: postponeDue(t.dueDate, ref.read(todayProvider)),
              )
            : t,
    ];
    return _undo(task);
  }

  /// 이번 회차 건너뛰기. 돌려주는 함수를 부르면 되돌린다. 열린 태스크가 아니면 아무것도 안 한다.
  void Function() skip(String id) {
    final task = _find(id);
    if (task.status != TaskStatus.pending) return () {};
    // 오늘이 아니라 건너뛴 회차의 예정일 기준 (docs/06 7절).
    _close(task.copyWith(status: TaskStatus.skipped), done: task.scheduledDate);
    return _undo(task);
  }

  /// 새 루틴과 첫 태스크(예정일 = 시작일)를 넣는다. [routine]의 id는 목록에 없는 값이어야 한다.
  void addRoutine(Routine routine) {
    if (state.any((t) => t.routine.id == routine.id)) {
      throw ArgumentError.value(routine.id, 'routine.id', '이미 있는 루틴');
    }
    final first = dateOnly(routine.startDate);
    state = [
      ...state,
      RoutineTask(
        id: '${routine.id}#0',
        routine: routine,
        scheduledDate: first,
        dueDate: first,
      ),
    ];
  }

  /// 온보딩 결과: 공간과 루틴을 통째로 바꾸고 공간 필터를 '전체'로 되돌린다.
  void replaceAll(List<String> spaces, List<Routine> routines) {
    ref.read(spacesProvider.notifier).replace(spaces);
    ref.read(spaceFilterProvider.notifier).select(null);
    state = [];
    routines.forEach(addRoutine);
  }

  /// 지난 날짜로 완료. 돌려주는 함수를 부르면 되돌린다. 열린 태스크가 아니면 아무것도 안 한다.
  /// [date]가 [RoutineDetail.pastDoneRange] 밖이면 오류.
  void Function() completeOn(String id, DateTime date) {
    final task = _find(id);
    if (task.status != TaskStatus.pending) return () {};
    final day = dateOnly(date);
    final range = buildRoutineDetail(
      state,
      task.routine.id,
      ref.read(todayProvider),
    )!.pastDoneRange;
    if (range == null || day.isBefore(range.first) || day.isAfter(range.last)) {
      throw ArgumentError.value(date, 'date', '고를 수 없는 날짜');
    }
    _close(
      task.copyWith(status: TaskStatus.done, doneOn: day),
      done: day,
    );
    return _undo(task);
  }

  /// 루틴 수정. 과거 기록은 두고, 주기·시작일이 바뀐 때만 열린 태스크를 다시 계산한다(docs/06 6절).
  void updateRoutine(Routine routine) {
    final own = state.where((t) => t.routine.id == routine.id);
    if (own.isEmpty) return;
    final old = own.last.routine;
    final rescheduled =
        old.ruleType != routine.ruleType ||
        old.ruleInterval != routine.ruleInterval ||
        dateOnly(old.startDate) != dateOnly(routine.startDate);
    final closed = [
      for (final t in own)
        if (t.status != TaskStatus.pending) t,
    ];
    // 주어진 마지막 기록 뒤에 올 예정일. 건너뛴 회차는 예정일이 기준(recordDate).
    DateTime dueAfter(RoutineTask? last) => calculateNextDue(
      ruleType: routine.ruleType,
      ruleInterval: routine.ruleInterval,
      startDate: routine.startDate,
      closed: last == null
          ? null
          : (scheduled: last.scheduledDate, done: last.recordDate),
    );
    final next = dueAfter(closed.lastOrNull);
    // 오늘 완료는 취소할 수 있으니, 돌아갈 날짜를 새 주기로 적어 둔다.
    // 끝낸 회차의 날짜를 바꾸면 홈의 완료 목록에서 빠질 수 있어 건드리지 않는다.
    final today = ref.read(todayProvider);
    final doneToday = closed.lastOrNull?.doneOn == today ? closed.last : null;
    final reopened = doneToday == null
        ? null
        : dueAfter(closed.length < 2 ? null : closed[closed.length - 2]);
    state = [
      for (final t in state)
        if (t.routine.id != routine.id)
          t
        else if (rescheduled && t.status == TaskStatus.pending)
          t.copyWith(routine: routine, scheduledDate: next, dueDate: next)
        else if (rescheduled && t.id == doneToday?.id)
          t.copyWith(routine: routine, reopenDate: reopened)
        else
          t.copyWith(routine: routine),
    ];
  }

  /// 루틴과 기록을 모두 지운다.
  void deleteRoutine(String routineId) {
    state = [
      for (final t in state)
        if (t.routine.id != routineId) t,
    ];
  }

  RoutineTask _find(String id) => state.firstWhere((t) => t.id == id);

  /// [closed]로 바꾸고 다음 태스크를 연다.
  void _close(RoutineTask closed, {required DateTime done}) {
    final routine = closed.routine;
    final next = calculateNextDue(
      ruleType: routine.ruleType,
      ruleInterval: routine.ruleInterval,
      startDate: routine.startDate,
      closed: (scheduled: closed.scheduledDate, done: done),
    );
    final count = state.where((t) => t.routine.id == routine.id).length;
    state = [
      for (final t in state) t.id == closed.id ? closed : t,
      RoutineTask(
        id: '${routine.id}#$count',
        routine: routine,
        scheduledDate: next,
        dueDate: next,
      ),
    ];
  }

  /// '되돌리기'. 그 뒤에 같은 루틴이 또 바뀌었으면 아무것도 안 한다(나중 기록이 지워짐).
  void Function() _undo(RoutineTask before) {
    List<RoutineTask> own() => [
      for (final t in state)
        if (t.routine.id == before.routine.id) t,
    ];
    final after = own();
    return () {
      if (listEquals(own(), after)) _restore(before);
    };
  }

  /// [task]를 되살리고, 그 뒤에 생긴 같은 루틴의 태스크는 버린다(열린 태스크는 항상 1개).
  void _restore(RoutineTask task) {
    final index = state.indexWhere((t) => t.id == task.id);
    if (index < 0) return;
    state = [
      for (var i = 0; i < state.length; i++)
        if (i == index)
          task
        else if (i < index || state[i].routine.id != task.routine.id)
          state[i],
    ];
  }
}
