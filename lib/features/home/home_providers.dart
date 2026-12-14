import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:homecleanhome/features/home/dummy_data.dart';
import 'package:homecleanhome/features/home/home_list.dart';
import 'package:homecleanhome/features/routine/schedule.dart';

// shortcut: 앱을 켠 채 자정을 넘기면 갱신되지 않음, DB 연결 때 앱 복귀 시 invalidate.
final todayProvider = Provider<DateTime>((ref) => dateOnly(DateTime.now()));

final homeTasksProvider = NotifierProvider<HomeTasks, List<RoutineTask>>(
  HomeTasks.new,
);

final spacesProvider = Provider<List<String>>((ref) => dummySpaces);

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

class SpaceFilter extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? space) => state = space;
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
          scheduledDate: task.scheduledDate,
          dueDate: task.dueDate,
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
    return () => _restore(task);
  }

  /// 이번 회차 건너뛰기. 돌려주는 함수를 부르면 되돌린다. 열린 태스크가 아니면 아무것도 안 한다.
  void Function() skip(String id) {
    final task = _find(id);
    if (task.status != TaskStatus.pending) return () {};
    // 오늘이 아니라 건너뛴 회차의 예정일 기준 (docs/06 7절).
    _close(task.copyWith(status: TaskStatus.skipped), done: task.scheduledDate);
    return () => _restore(task);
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
