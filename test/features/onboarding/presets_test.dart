import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homecleanhome/features/home/home_providers.dart';
import 'package:homecleanhome/features/onboarding/presets.dart';

final today = DateTime(2026, 12, 31);

ProviderContainer container() {
  final c = ProviderContainer(
    overrides: [todayProvider.overrideWithValue(today)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('집 형태별 기본 공간', () {
    expect(defaultSpaces(HouseType.oneRoom), ['욕실', '주방', '침실', '현관']);
    expect(defaultSpaces(HouseType.twoRoom), [
      ...defaultSpaces(HouseType.oneRoom),
      '거실',
      '베란다',
    ]);
    expect(defaultSpaces(HouseType.threeRoom), presetSpaces);
  });

  test('프리셋 표: 끔 4개, 공간은 모두 목록 안', () {
    expect(presets.where((p) => !p.enabled).map((p) => p.title), [
      '정수기 필터 교체',
      '에어컨 필터 청소',
      '공기청정기 필터 교체',
      '화분 물 주기',
    ]);
    expect(presets.every((p) => presetSpaces.contains(p.space)), isTrue);
  });

  test('첫 예정일: 주기 짧은 순(같으면 표 순서), 하루 2개씩, 오전 9시', () {
    // 순서를 섞어 넣어도 결과는 같다. 12/31에서 시작해 해를 넘긴다.
    final routines = presetRoutines(
      presets.where((p) => p.enabled).toList().reversed,
      today,
    );

    expect(
      [for (final r in routines) (r.title, r.startDate)],
      [
        ('변기 청소', DateTime(2026, 12, 31)),
        ('욕실 배수구 청소', DateTime(2026, 12, 31)),
        ('냉장고 정리', DateTime(2027, 1, 1)),
        ('침구 세탁', DateTime(2027, 1, 1)),
        ('현관 바닥 청소', DateTime(2027, 1, 2)),
        ('수세미 교체', DateTime(2027, 1, 2)),
        ('세탁조 청소', DateTime(2027, 1, 3)),
        ('칫솔 교체', DateTime(2027, 1, 3)),
      ],
    );
    expect(
      routines.every(
        (r) =>
            r.notifyEnabled &&
            r.notifyAdvanceDays == 0 &&
            r.notifyTime == const Duration(hours: 9),
      ),
      isTrue,
    );
  });

  test('적용: 더미 루틴·공간이 바뀌고 필터는 전체', () {
    final c = container();
    c.read(spaceFilterProvider.notifier).select('거실');

    c.read(homeTasksProvider.notifier).replaceAll([
      '욕실',
      '서재',
    ], presetRoutines(presets.where((p) => p.space == '욕실'), today));

    expect(c.read(spacesProvider), ['욕실', '서재']);
    expect(c.read(spaceFilterProvider), isNull);
    final tasks = c.read(homeTasksProvider);
    expect(tasks.map((t) => t.routine.title), ['변기 청소', '욕실 배수구 청소', '칫솔 교체']);
    expect(tasks.every((t) => t.dueDate == t.routine.startDate), isTrue);
  });

  test('루틴을 모두 꺼도 적용된다', () {
    final c = container();
    c.read(homeTasksProvider.notifier).replaceAll(['욕실'], []);

    expect(c.read(homeTasksProvider), isEmpty);
    expect(c.read(homeListProvider).totalCount, 0);
  });
}
