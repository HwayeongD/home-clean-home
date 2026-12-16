import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homecleanhome/features/home/home_list.dart';
import 'package:homecleanhome/features/home/home_providers.dart';
import 'package:homecleanhome/features/routine/schedule.dart';

/// 2026-12-14 는 월요일.
final today = DateTime(2026, 12, 14);

ProviderContainer container([DateTime? now]) {
  final c = ProviderContainer(
    overrides: [todayProvider.overrideWithValue(now ?? today)],
  );
  addTearDown(c.dispose);
  return c;
}

Routine c0() => container().read(homeTasksProvider).first.routine;

List<String> titles(List<RoutineTask> tasks) => [
  for (final t in tasks) t.routine.title,
];

RoutineTask find(HomeList list, String title) => [
  ...list.overdue,
  ...list.today,
  ...list.upcoming,
].firstWhere((t) => t.routine.title == title);

void main() {
  test('더미 데이터: 세 묶음, 남은 3개, 4개 중 1개 완료', () {
    final list = container().read(homeListProvider);

    expect(titles(list.overdue), ['냉장고 정리']);
    expect(titles(list.today), ['몬스테라 물 주기', '욕실 배수구 청소', '침구 세탁']);
    expect(titles(list.upcoming), ['정수기 필터 교체', '에어컨 필터 청소', '침구 세탁']);
    expect((list.doneCount, list.totalCount, list.remainingCount), (1, 4, 3));
  });

  test('날짜는 오늘 기준: 다른 날에 실행해도 같은 모습', () {
    final list = container(DateTime(2028, 2, 27)).read(homeListProvider);

    expect(
      (list.overdue.length, list.today.length, list.upcoming.length),
      (1, 3, 3),
    );
  });

  test('공간 필터는 목록만 거르고 개수는 집 전체', () {
    final c = container();
    c.read(spaceFilterProvider.notifier).select('주방');
    final list = c.read(homeListProvider);

    expect(titles(list.overdue), ['냉장고 정리']);
    expect(list.today, isEmpty);
    expect(titles(list.upcoming), ['정수기 필터 교체']);
    expect((list.doneCount, list.totalCount), (1, 4));
  });

  test('체크: 그 자리에 완료로 남고, 다음 태스크가 생긴다. 다시 누르면 취소', () {
    final c = container();
    final id = find(c.read(homeListProvider), '냉장고 정리').id;
    final tasks = c.read(homeTasksProvider.notifier);
    final before = c.read(homeTasksProvider).length;

    tasks.toggleDone(id);
    var list = c.read(homeListProvider);
    expect(list.overdue.single.status, TaskStatus.done);
    expect(list.overdue.single.doneOn, today);
    expect((list.doneCount, list.totalCount), (2, 4));
    // 2주마다라 다음은 12/28, 7일 밖이라 목록에는 안 보인다.
    expect(c.read(homeTasksProvider).last.dueDate, DateTime(2026, 12, 28));

    tasks.toggleDone(id);
    list = c.read(homeListProvider);
    expect(list.overdue.single.status, TaskStatus.pending);
    expect(list.overdue.single.doneOn, isNull);
    expect(c.read(homeTasksProvider).length, before);
  });

  test('다 끝내면 남은 개수 0', () {
    final c = container();
    final tasks = c.read(homeTasksProvider.notifier);
    for (final title in ['냉장고 정리', '몬스테라 물 주기', '욕실 배수구 청소']) {
      tasks.toggleDone(find(c.read(homeListProvider), title).id);
    }
    final list = c.read(homeListProvider);
    expect((list.remainingCount, list.totalCount), (0, 4));
  });

  test('미루기: 밀린 일도 내일로 가고, 되돌리기로 원래대로', () {
    final c = container();
    final id = find(c.read(homeListProvider), '냉장고 정리').id;

    final undo = c.read(homeTasksProvider.notifier).postpone(id);
    var list = c.read(homeListProvider);
    expect(list.overdue, isEmpty);
    expect(find(list, '냉장고 정리').dueDate, DateTime(2026, 12, 15));
    expect(list.totalCount, 3);

    undo();
    list = c.read(homeListProvider);
    expect(list.overdue.single.dueDate, DateTime(2026, 12, 12));
    expect(list.totalCount, 4);
  });

  test('건너뛰기: 그 회차 예정일 기준으로 다음이 생기고, 완료로 세지 않는다. 되돌리기', () {
    final c = container();
    final id = find(c.read(homeListProvider), '냉장고 정리').id;
    final before = c.read(homeTasksProvider).length;

    final undo = c.read(homeTasksProvider.notifier).skip(id);
    var list = c.read(homeListProvider);
    expect(list.overdue, isEmpty);
    expect((list.doneCount, list.totalCount), (1, 3));
    // 예정 12/12 + 2주
    expect(c.read(homeTasksProvider).last.dueDate, DateTime(2026, 12, 26));

    undo();
    list = c.read(homeListProvider);
    expect(list.overdue.single.id, id);
    expect(c.read(homeTasksProvider).length, before);
  });

  test('건너뛴 뒤 다음 회차를 체크했으면 되돌리기는 무시: 나중 기록이 남는다', () {
    final c = container();
    final tasks = c.read(homeTasksProvider.notifier);
    final water = find(c.read(homeListProvider), '몬스테라 물 주기');

    final undo = tasks.skip(water.id);
    tasks.toggleDone(c.read(homeTasksProvider).last.id);
    final after = c.read(homeTasksProvider);
    undo();
    expect(c.read(homeTasksProvider), same(after));

    final open = c
        .read(homeTasksProvider)
        .where(
          (t) =>
              t.routine.id == water.routine.id &&
              t.status == TaskStatus.pending,
        );
    expect(open.length, 1);
  });

  test('체크한 행은 미루기·건너뛰기가 안 된다', () {
    final c = container();
    final tasks = c.read(homeTasksProvider.notifier);
    final id = find(c.read(homeListProvider), '냉장고 정리').id;
    tasks.toggleDone(id);
    final checked = c.read(homeTasksProvider);

    tasks.skip(id);
    tasks.postpone(id);

    expect(c.read(homeTasksProvider), same(checked));
  });

  test('다가오는 일은 7일 뒤까지, 8일 뒤는 빠진다', () {
    final routine = c0();
    RoutineTask due(int days) {
      final date = DateTime(today.year, today.month, today.day + days);
      return RoutineTask(
        id: '$days',
        routine: routine,
        scheduledDate: date,
        dueDate: date,
      );
    }

    final list = buildHomeList([due(1), due(7), due(8)], today);

    expect([for (final t in list.upcoming) t.id], ['1', '7']);
  });

  group('루틴 추가', () {
    Routine routine(String id, DateTime start) => Routine(
      id: id,
      title: '새 루틴 $id',
      space: '욕실',
      category: RoutineCategory.cleaning,
      ruleType: RuleType.everyNWeeks,
      ruleInterval: 2,
      startDate: start,
      notifyTime: const Duration(hours: 9),
    );

    test('시작일이 오늘이면 오늘 묶음에 들어가고 남은 개수가 는다', () {
      final c = container();
      c.read(homeTasksProvider.notifier).addRoutine(routine('a', today));
      final list = c.read(homeListProvider);

      expect(titles(list.today), contains('새 루틴 a'));
      expect((list.doneCount, list.totalCount), (1, 5));
    });

    test('시작일이 3일 뒤면 다가오는 일, 8일 뒤면 홈에 안 보인다', () {
      final c = container();
      final tasks = c.read(homeTasksProvider.notifier);
      tasks.addRoutine(routine('a', DateTime(2026, 12, 17)));
      tasks.addRoutine(routine('b', DateTime(2026, 12, 22)));
      final list = c.read(homeListProvider);

      expect(titles(list.upcoming), contains('새 루틴 a'));
      expect(
        titles([...list.overdue, ...list.today, ...list.upcoming]),
        isNot(contains('새 루틴 b')),
      );
      expect(list.totalCount, 4);
    });

    test('첫 태스크 날짜는 시각을 버린 시작일', () {
      final c = container();
      c
          .read(homeTasksProvider.notifier)
          .addRoutine(routine('a', DateTime(2026, 12, 14, 18, 30)));
      final task = c.read(homeTasksProvider).last;

      expect(
        (task.id, task.scheduledDate, task.dueDate, task.status),
        ('a#0', today, today, TaskStatus.pending),
      );
    });

    test('추가한 루틴을 체크하면 주기만큼 뒤에 다음 회차가 열린다', () {
      final c = container();
      final tasks = c.read(homeTasksProvider.notifier);
      tasks.addRoutine(routine('a', today));
      tasks.toggleDone('a#0');

      final next = c.read(homeTasksProvider).last;
      expect((next.id, next.dueDate), ('a#1', DateTime(2026, 12, 28)));
    });

    test('이미 있는 id면 넣지 않고 오류', () {
      final c = container();
      final tasks = c.read(homeTasksProvider.notifier);
      final before = c.read(homeTasksProvider).length;

      expect(
        () => tasks.addRoutine(routine('fridge', today)),
        throwsArgumentError,
      );
      expect(c.read(homeTasksProvider).length, before);
    });
  });

  group('상세: 이력과 평균', () {
    test('최신순, 건너뜀 포함, 평균은 완료만', () {
      final d = container().read(routineDetailProvider('drain'))!;

      expect(
        [for (final t in d.history) (t.recordDate, t.status)],
        [
          (DateTime(2026, 11, 30), TaskStatus.done),
          (DateTime(2026, 11, 16), TaskStatus.skipped),
          (DateTime(2026, 11, 2), TaskStatus.done),
        ],
      );
      expect(d.averageDays, 28);
      expect(d.openTask.dueDate, today);
      expect(d.doneToday, isNull);
    });

    test('평균은 반올림, 완료 2번 미만이면 없음', () {
      final c = container();
      expect(c.read(routineDetailProvider('aircon'))!.averageDays, isNull);
      // 11/23, 11/30, 12/7, 12/14 → 7일
      c.read(homeTasksProvider.notifier).toggleDone('monstera#3');
      expect(c.read(routineDetailProvider('monstera'))!.averageDays, 7);
      // 냉장고: 11/14, 11/28, 12/14 → 15일
      c.read(homeTasksProvider.notifier).toggleDone('fridge#2');
      expect(c.read(routineDetailProvider('fridge'))!.averageDays, 15);
    });

    test('없는 루틴은 null', () {
      expect(container().read(routineDetailProvider('nope')), isNull);
    });
  });

  group('지난 날짜로 완료', () {
    test('범위: 마지막 완료일 다음 날~어제, 기록 없으면 1년 전부터', () {
      final c = container();
      expect(c.read(routineDetailProvider('fridge'))!.pastDoneRange, (
        first: DateTime(2026, 11, 29),
        last: DateTime(2026, 12, 13),
      ));
      expect(
        c.read(routineDetailProvider('aircon'))!.pastDoneRange!.first,
        DateTime(2025, 12, 14),
      );
      expect(c.read(routineDetailProvider('laundry'))!.pastDoneRange, isNull);
    });

    test('그 날짜 기준으로 다음이 생기고, 되돌리기', () {
      final c = container();
      final before = c.read(homeTasksProvider).length;
      final undo = c
          .read(homeTasksProvider.notifier)
          .completeOn('fridge#2', DateTime(2026, 12, 10));

      final d = c.read(routineDetailProvider('fridge'))!;
      expect(d.history.first.doneOn, DateTime(2026, 12, 10));
      expect(d.openTask.dueDate, DateTime(2026, 12, 24));

      undo();
      expect(c.read(homeTasksProvider).length, before);
    });

    test('범위 밖 날짜는 오류', () {
      final tasks = container().read(homeTasksProvider.notifier);
      for (final date in [today, DateTime(2026, 11, 28)]) {
        expect(() => tasks.completeOn('fridge#2', date), throwsArgumentError);
      }
    });
  });

  test('예정일 전에 완료하면 오늘 기준으로 다음이 생기고, 취소하면 원래대로', () {
    final c = container();
    final tasks = c.read(homeTasksProvider.notifier);
    tasks.toggleDone('aircon#0'); // 예정 12/19

    final d = c.read(routineDetailProvider('aircon'))!;
    expect(d.doneToday!.id, 'aircon#0');
    expect(d.openTask.dueDate, DateTime(2027, 3, 14));
    // 끝낸 회차가 '다가오는 일'에 남지 않는다.
    expect(
      titles(c.read(homeListProvider).upcoming),
      isNot(contains('에어컨 필터 청소')),
    );

    tasks.toggleDone('aircon#0');
    expect(
      c.read(routineDetailProvider('aircon'))!.openTask.dueDate,
      DateTime(2026, 12, 19),
    );
  });

  group('수정·삭제', () {
    Routine edit(Routine r, {String? title, int? interval, DateTime? start}) =>
        Routine(
          id: r.id,
          title: title ?? r.title,
          space: r.space,
          category: r.category,
          ruleType: r.ruleType,
          ruleInterval: interval ?? r.ruleInterval,
          startDate: start ?? r.startDate,
          notifyTime: r.notifyTime,
        );

    RoutineDetail detail(ProviderContainer c, String id) =>
        c.read(routineDetailProvider(id))!;

    test('이름만 바꾸면 미뤄둔 날짜는 그대로', () {
      final c = container();
      final tasks = c.read(homeTasksProvider.notifier);
      tasks.postpone('fridge#2');
      tasks.updateRoutine(edit(detail(c, 'fridge').routine, title: '김치냉장고'));

      final d = detail(c, 'fridge');
      expect(d.openTask.dueDate, DateTime(2026, 12, 15));
      expect({for (final t in d.history) t.routine.title}, {'김치냉장고'});
    });

    test('주기를 바꾸면 마지막으로 닫은 회차 기준으로 다시 계산', () {
      final c = container();
      c
          .read(homeTasksProvider.notifier)
          .updateRoutine(edit(detail(c, 'fridge').routine, interval: 3));

      // 마지막 완료 11/28 + 3주
      expect(detail(c, 'fridge').openTask.dueDate, DateTime(2026, 12, 19));
      expect(detail(c, 'fridge').history.length, 2);
    });

    test('건너뛴 회차 뒤에 주기를 바꾸면 그 회차 예정일 기준', () {
      final c = container();
      final tasks = c.read(homeTasksProvider.notifier);
      tasks.skip('fridge#2'); // 예정 12/12
      tasks.updateRoutine(edit(detail(c, 'fridge').routine, interval: 3));

      expect(detail(c, 'fridge').openTask.dueDate, DateTime(2027, 1, 2));
    });

    test('오늘 완료한 뒤 주기를 바꾸고 취소해도 옛 날짜로 돌아가지 않는다', () {
      final c = container();
      final tasks = c.read(homeTasksProvider.notifier);
      tasks.toggleDone('fridge#2'); // 원래 예정 12/12
      tasks.updateRoutine(edit(detail(c, 'fridge').routine, interval: 3));
      expect(detail(c, 'fridge').openTask.dueDate, DateTime(2027, 1, 4));
      // 새 주기로는 예정일이 앞날이지만, 오늘 한 완료는 홈에 그대로 남는다.
      final list = c.read(homeListProvider);
      expect((list.doneCount, list.totalCount), (2, 4));

      tasks.toggleDone('fridge#2');
      // 마지막 완료 11/28 + 3주
      expect(detail(c, 'fridge').openTask.dueDate, DateTime(2026, 12, 19));
    });

    test('기록이 없으면 새 시작일이 예정일', () {
      final c = container();
      final start = DateTime(2026, 12, 20);
      c
          .read(homeTasksProvider.notifier)
          .updateRoutine(edit(detail(c, 'aircon').routine, start: start));

      expect(detail(c, 'aircon').openTask.dueDate, start);
    });

    test('수정한 뒤의 되돌리기는 무시', () {
      final c = container();
      final tasks = c.read(homeTasksProvider.notifier);
      final undo = tasks.skip('fridge#2');
      tasks.updateRoutine(edit(detail(c, 'fridge').routine, title: '새 이름'));
      final after = c.read(homeTasksProvider);

      undo();
      expect(c.read(homeTasksProvider), same(after));
    });

    test('삭제하면 기록까지 사라지고, 되돌리기로 살아나지 않는다', () {
      final c = container();
      final tasks = c.read(homeTasksProvider.notifier);
      final undo = tasks.skip('fridge#2');
      tasks.deleteRoutine('fridge');
      undo();

      expect(c.read(routineDetailProvider('fridge')), isNull);
      expect(
        c.read(homeTasksProvider).where((t) => t.routine.id == 'fridge'),
        isEmpty,
      );
    });
  });
}
