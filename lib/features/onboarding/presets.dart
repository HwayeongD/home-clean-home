// 한국 집 프리셋. 표와 규칙: docs/plans/2026-12-16-onboarding-screen.md
import 'package:homecleanhome/features/home/home_list.dart';
import 'package:homecleanhome/features/routine/schedule.dart';

enum HouseType { oneRoom, twoRoom, threeRoom }

const presetSpaces = ['욕실', '주방', '침실', '현관', '거실', '베란다', '다용도실'];

/// 집 형태에서 처음에 체크되는 공간.
List<String> defaultSpaces(HouseType type) =>
    presetSpaces.sublist(0, switch (type) {
      HouseType.oneRoom => 4,
      HouseType.twoRoom => 6,
      HouseType.threeRoom => 7,
    });

class Preset {
  const Preset(
    this.space,
    this.title,
    this.ruleType,
    this.interval,
    this.category, {
    this.enabled = true,
  });

  final String space;
  final String title;
  final RuleType ruleType;
  final int interval;
  final RoutineCategory category;

  /// 처음에 켜져 있는지.
  final bool enabled;
}

const _weeks = RuleType.everyNWeeks;
const _months = RuleType.everyNMonths;
const _clean = RoutineCategory.cleaning;
const _supply = RoutineCategory.supply;

const presets = [
  Preset('욕실', '욕실 배수구 청소', _weeks, 2, _clean),
  Preset('욕실', '변기 청소', _weeks, 1, _clean),
  Preset('욕실', '칫솔 교체', _months, 3, _supply),
  Preset('주방', '수세미 교체', _months, 1, _supply),
  Preset('주방', '냉장고 정리', _weeks, 2, _clean),
  Preset('주방', '정수기 필터 교체', _months, 6, _supply, enabled: false),
  Preset('침실', '침구 세탁', _weeks, 2, _clean),
  Preset('거실', '에어컨 필터 청소', _months, 1, _clean, enabled: false),
  Preset('거실', '공기청정기 필터 교체', _months, 6, _supply, enabled: false),
  Preset('베란다', '화분 물 주기', _weeks, 1, RoutineCategory.plant, enabled: false),
  Preset('현관', '현관 바닥 청소', _weeks, 2, _clean),
  Preset('다용도실', '세탁조 청소', _months, 1, _clean),
];

/// 고른 프리셋을 루틴으로. 주기가 짧은 것부터(같으면 표 순서) 오늘부터 하루 2개씩.
List<Routine> presetRoutines(Iterable<Preset> chosen, DateTime today) {
  // 정렬용 대략의 일수. 프리셋은 주·개월만 쓴다.
  int days(Preset p) => p.interval * (p.ruleType == _months ? 30 : 7);
  final sorted = chosen.toList()
    // List.sort는 순서를 보장하지 않아 표 위치로 한 번 더 비교한다.
    ..sort((a, b) {
      final byPeriod = days(a).compareTo(days(b));
      return byPeriod != 0
          ? byPeriod
          : presets.indexOf(a).compareTo(presets.indexOf(b));
    });
  return [
    for (final (i, p) in sorted.indexed)
      Routine(
        id: 'preset-${presets.indexOf(p)}',
        title: p.title,
        space: p.space,
        category: p.category,
        ruleType: p.ruleType,
        ruleInterval: p.interval,
        startDate: DateTime(today.year, today.month, today.day + i ~/ 2),
        notifyTime: const Duration(hours: 9),
      ),
  ];
}
