import 'package:flutter_test/flutter_test.dart';
import 'package:homecleanhome/features/routine/schedule.dart';

DateTime d(int y, int m, int day) => DateTime(y, m, day);

void main() {
  final start = d(2026, 1, 1);

  group('calculateNextDue', () {
    test('기록 없음: 시작일', () {
      final r = calculateNextDue(
        ruleType: RuleType.everyNDays,
        ruleInterval: 7,
        startDate: start,
      );
      expect(r, start);
    });

    test('기록 없음: 매주 N요일도 시작일 그대로', () {
      final r = calculateNextDue(
        ruleType: RuleType.weekly,
        ruleWeekdays: [DateTime.friday],
        startDate: start, // 2026-01-01은 목요일
      );
      expect(r, start);
    });

    test('매일: 완료일 + 1일', () {
      final r = calculateNextDue(
        ruleType: RuleType.daily,
        startDate: start,
        lastDoneDate: d(2026, 1, 10),
      );
      expect(r, d(2026, 1, 11));
    });

    test('N일마다: 제때 완료', () {
      final r = calculateNextDue(
        ruleType: RuleType.everyNDays,
        ruleInterval: 7,
        startDate: start,
        lastDoneDate: d(2026, 1, 8),
      );
      expect(r, d(2026, 1, 15));
    });

    test('N일마다: 늦게 완료하면 그만큼 밀림', () {
      final r = calculateNextDue(
        ruleType: RuleType.everyNDays,
        ruleInterval: 7,
        startDate: start,
        lastDoneDate: d(2026, 1, 12), // 예정 1/8, 4일 늦음
      );
      expect(r, d(2026, 1, 19));
    });

    test('지난 날짜로 완료하면 그 날짜 기준 (시간이 섞여도 날짜만 본다)', () {
      final r = calculateNextDue(
        ruleType: RuleType.everyNDays,
        ruleInterval: 3,
        startDate: start,
        lastDoneDate: DateTime(2026, 2, 1, 23, 59), // 어제 한 일을 오늘 기록
      );
      expect(r, d(2026, 2, 4));
    });

    test('고정 일정: 늦게 완료해도 원래 간격 유지', () {
      final r = calculateNextDue(
        ruleType: RuleType.everyNDays,
        ruleInterval: 7,
        startDate: start, // 1/1, 1/8, 1/15 ...
        fixedSchedule: true,
        lastDoneDate: d(2026, 1, 12),
      );
      expect(r, d(2026, 1, 15));
    });

    test('고정 일정: 완료일이 예정일과 같으면 다음 간격 날짜', () {
      final r = calculateNextDue(
        ruleType: RuleType.everyNDays,
        ruleInterval: 7,
        startDate: start,
        fixedSchedule: true,
        lastDoneDate: d(2026, 1, 8),
      );
      expect(r, d(2026, 1, 15));
    });

    test('고정 일정: 시작일보다 이른 완료는 시작일', () {
      final r = calculateNextDue(
        ruleType: RuleType.everyNDays,
        ruleInterval: 7,
        startDate: start,
        fixedSchedule: true,
        lastDoneDate: d(2025, 12, 25),
      );
      expect(r, start);
    });

    test('고정 일정: N주마다도 원래 간격 유지', () {
      final r = calculateNextDue(
        ruleType: RuleType.everyNWeeks,
        ruleInterval: 2,
        startDate: start, // 1/1, 1/15, 1/29
        fixedSchedule: true,
        lastDoneDate: d(2026, 1, 20),
      );
      expect(r, d(2026, 1, 29));
    });

    test('고정 일정: N개월마다는 시작일 기준으로 말일 보정 (1/31 -> 2/28 -> 3/31)', () {
      final s = d(2026, 1, 31);
      final r = calculateNextDue(
        ruleType: RuleType.everyNMonths,
        ruleInterval: 1,
        startDate: s,
        fixedSchedule: true,
        lastDoneDate: d(2026, 2, 28),
      );
      expect(r, d(2026, 3, 31));
    });

    test('N주마다: 완료일 + 14일', () {
      final r = calculateNextDue(
        ruleType: RuleType.everyNWeeks,
        ruleInterval: 2,
        startDate: start,
        lastDoneDate: d(2026, 1, 5),
      );
      expect(r, d(2026, 1, 19));
    });

    test('매주 N요일: 같은 요일에 완료하면 다음 지정 요일', () {
      // 2026-01-05 월요일, 월·목 지정 -> 목요일
      final r = calculateNextDue(
        ruleType: RuleType.weekly,
        ruleWeekdays: [DateTime.monday, DateTime.thursday],
        startDate: start,
        lastDoneDate: d(2026, 1, 5),
      );
      expect(r, d(2026, 1, 8));
    });

    test('매주 N요일: 같은 요일 하나만 지정하면 다음 주 같은 요일', () {
      final r = calculateNextDue(
        ruleType: RuleType.weekly,
        ruleWeekdays: [DateTime.monday],
        startDate: start,
        lastDoneDate: d(2026, 1, 5),
      );
      expect(r, d(2026, 1, 12));
    });

    test('매주 N요일: 다른 요일에 완료하면 다음 날부터 가장 가까운 지정 요일', () {
      // 2026-01-07 수요일 -> 월·목 중 목요일
      final r = calculateNextDue(
        ruleType: RuleType.weekly,
        ruleWeekdays: [DateTime.monday, DateTime.thursday],
        startDate: start,
        lastDoneDate: d(2026, 1, 7),
      );
      expect(r, d(2026, 1, 8));
    });

    test('매주 N요일: 주를 넘겨 다음 지정 요일 (금요일 완료 -> 월요일)', () {
      final r = calculateNextDue(
        ruleType: RuleType.weekly,
        ruleWeekdays: [DateTime.monday, DateTime.thursday],
        startDate: start,
        lastDoneDate: d(2026, 1, 9),
      );
      expect(r, d(2026, 1, 12));
    });

    test('매주: 요일을 안 정하면 시작일의 요일', () {
      final r = calculateNextDue(
        ruleType: RuleType.weekly,
        startDate: start, // 목요일
        lastDoneDate: d(2026, 1, 8),
      );
      expect(r, d(2026, 1, 15));
    });

    test('N개월마다: 1월 31일 + 1개월은 2월 28일', () {
      final r = calculateNextDue(
        ruleType: RuleType.everyNMonths,
        ruleInterval: 1,
        startDate: start,
        lastDoneDate: d(2026, 1, 31),
      );
      expect(r, d(2026, 2, 28));
    });

    test('N개월마다: 윤년이면 2월 29일', () {
      final r = calculateNextDue(
        ruleType: RuleType.everyNMonths,
        ruleInterval: 1,
        startDate: start,
        lastDoneDate: d(2028, 1, 31),
      );
      expect(r, d(2028, 2, 29));
    });

    test('N개월마다: 연도를 넘김 (11/30 + 3개월)', () {
      final r = calculateNextDue(
        ruleType: RuleType.everyNMonths,
        ruleInterval: 3,
        startDate: start,
        lastDoneDate: d(2026, 11, 30),
      );
      expect(r, d(2027, 2, 28));
    });

    test('연말 넘김: 12/20 + 2주', () {
      final r = calculateNextDue(
        ruleType: RuleType.everyNWeeks,
        ruleInterval: 2,
        startDate: start,
        lastDoneDate: d(2026, 12, 20),
      );
      expect(r, d(2027, 1, 3));
    });

    // DST가 있는 시간대에서만 의미가 있다: `TZ=America/New_York flutter test` (CI가 이렇게 돌린다, .github/workflows/ci.yml).
    // 한국 시간대에서는 항상 통과한다.
    test('DST 시작(3/8)·종료(11/1) 구간을 지나도 날짜가 어긋나지 않음', () {
      expect(
        calculateNextDue(
          ruleType: RuleType.everyNDays,
          ruleInterval: 3,
          startDate: start,
          lastDoneDate: d(2026, 3, 7),
        ),
        d(2026, 3, 10),
      );
      expect(
        calculateNextDue(
          ruleType: RuleType.everyNDays,
          ruleInterval: 3,
          startDate: start,
          lastDoneDate: d(2026, 10, 30),
        ),
        d(2026, 11, 2),
      );
      expect(
        calculateNextDue(
          ruleType: RuleType.everyNWeeks,
          ruleInterval: 1,
          startDate: start,
          fixedSchedule: true,
          lastDoneDate: d(2026, 3, 5),
        ),
        d(2026, 3, 12),
      );
    });

    test('간격이 0 이하여도 멈추지 않고 정확히 1로 계산', () {
      // 마지막 완료 1/10, 시작 1/1. 간격 0과 음수는 모두 1과 같은 결과여야 한다.
      // (완료 기준은 1/10 + 1, 고정 일정은 시작일 1/1 + k*1 중 1/10 이후 첫 날짜)
      final expected = {
        (RuleType.daily, false): d(2026, 1, 11),
        (RuleType.daily, true): d(2026, 1, 11),
        (RuleType.everyNDays, false): d(2026, 1, 11),
        (RuleType.everyNDays, true): d(2026, 1, 11),
        (RuleType.everyNWeeks, false): d(2026, 1, 17),
        (RuleType.everyNWeeks, true): d(2026, 1, 15),
        (RuleType.everyNMonths, false): d(2026, 2, 10),
        (RuleType.everyNMonths, true): d(2026, 2, 1),
      };
      for (final entry in expected.entries) {
        for (final interval in [0, -3]) {
          final r = calculateNextDue(
            ruleType: entry.key.$1,
            ruleInterval: interval,
            startDate: start,
            lastDoneDate: d(2026, 1, 10),
            fixedSchedule: entry.key.$2,
          );
          expect(r, entry.value, reason: '${entry.key} interval=$interval');
        }
      }
    });

    test('매주: 시작일보다 앞선 날짜로 완료하면 시작일 이후 첫 지정 요일', () {
      // 시작 2026-01-01(목), 월요일 규칙, 12/25(목) 완료 → 12/29(월)이 아니라 1/5(월)
      for (final fixed in [false, true]) {
        final r = calculateNextDue(
          ruleType: RuleType.weekly,
          ruleWeekdays: [DateTime.monday],
          startDate: start,
          lastDoneDate: d(2025, 12, 25),
          fixedSchedule: fixed,
        );
        expect(r, d(2026, 1, 5));
      }
    });

    test('매주: 시작일 당일이 지정 요일이면 이전 완료는 당일, 당일 완료는 다음 주', () {
      // 시작 2026-01-01(목), 목요일 규칙
      DateTime next(DateTime done) => calculateNextDue(
        ruleType: RuleType.weekly,
        ruleWeekdays: [DateTime.thursday],
        startDate: start,
        lastDoneDate: done,
      );
      expect(next(d(2025, 12, 25)), d(2026, 1, 1));
      expect(next(d(2026, 1, 1)), d(2026, 1, 8));
    });

    test('시작일보다 앞선 날짜로 완료해도 예정일은 시작일 이후', () {
      final r = calculateNextDue(
        ruleType: RuleType.everyNDays,
        ruleInterval: 3,
        startDate: start,
        lastDoneDate: d(2025, 12, 25),
      );
      expect(r, start);
    });

    test('고정 일정: 예정일보다 일찍 끝내면 그 회차는 끝낸 것', () {
      DateTime next(RuleType type, DateTime done, DateTime due) =>
          calculateNextDue(
            ruleType: type,
            ruleInterval: type == RuleType.everyNDays ? 7 : 1,
            ruleWeekdays: [DateTime.thursday],
            startDate: start,
            lastDoneDate: done,
            fixedSchedule: true,
            dueDate: due,
          );
      // 시작 1/1(목), 예정 1/8을 1/7에 완료 → 1/15
      expect(
        next(RuleType.everyNDays, d(2026, 1, 7), d(2026, 1, 8)),
        d(2026, 1, 15),
      );
      expect(
        next(RuleType.weekly, d(2026, 1, 7), d(2026, 1, 8)),
        d(2026, 1, 15),
      );
      // 예정 2/1을 1/31에 완료 → 3/1
      expect(
        next(RuleType.everyNMonths, d(2026, 1, 31), d(2026, 2, 1)),
        d(2026, 3, 1),
      );
      // 늦게 완료하면 완료일 기준(지난 회차를 다시 띄우지 않음)
      expect(
        next(RuleType.everyNDays, d(2026, 1, 20), d(2026, 1, 8)),
        d(2026, 1, 22),
      );
    });

    test('완료 기준: 일찍 끝내면 예정일과 상관없이 완료일부터 센다', () {
      final r = calculateNextDue(
        ruleType: RuleType.everyNDays,
        ruleInterval: 7,
        startDate: start,
        lastDoneDate: d(2026, 1, 7),
        dueDate: d(2026, 1, 8),
      );
      expect(r, d(2026, 1, 14));
    });
  });

  group('미루기 · 건너뛰기', () {
    test('미루기: 이번 회차만 +1일', () {
      // 당일에 미루면 다음 날
      expect(postponeDue(d(2026, 1, 31), d(2026, 1, 31)), d(2026, 2, 1));
    });

    test('미루기: 밀린 일은 원래 예정일이 아니라 내일로', () {
      expect(postponeDue(d(2026, 1, 1), d(2026, 1, 10)), d(2026, 1, 11));
    });

    test('미루기: 아직 안 된 일은 예정일 다음 날', () {
      expect(postponeDue(d(2026, 1, 20), d(2026, 1, 10)), d(2026, 1, 21));
    });

    test('미루기: 다음 회차는 영향 없음 - 고정 일정이면 미룬 날 완료해도 원래 간격', () {
      // 시작 1/1, 7일마다 고정. 예정 1/8을 1/9로 미루고 1/9에 완료 → 다음은 1/15 (1/16 아님)
      final due = calculateNextDue(
        ruleType: RuleType.everyNDays,
        ruleInterval: 7,
        startDate: start,
        lastDoneDate: d(2026, 1, 1),
        fixedSchedule: true,
      );
      expect(due, d(2026, 1, 8));
      final postponed = postponeDue(due, due);
      expect(postponed, d(2026, 1, 9));
      final next = calculateNextDue(
        ruleType: RuleType.everyNDays,
        ruleInterval: 7,
        startDate: start,
        lastDoneDate: postponed, // 미룬 날 완료
        fixedSchedule: true,
      );
      expect(next, d(2026, 1, 15));
    });

    test('미루기: 완료 기준이면 미룬 날 완료한 날짜부터 다시 센다', () {
      final next = calculateNextDue(
        ruleType: RuleType.everyNDays,
        ruleInterval: 7,
        startDate: start,
        lastDoneDate: postponeDue(d(2026, 1, 8), d(2026, 1, 8)), // 1/9 완료
      );
      expect(next, d(2026, 1, 16));
    });

    test('건너뛰기: 예정일에 한 것으로 보고 다음 회차로', () {
      final r = calculateNextDueAfterSkip(
        ruleType: RuleType.everyNDays,
        ruleInterval: 7,
        startDate: start,
        dueDate: d(2026, 1, 8),
      );
      expect(r, d(2026, 1, 15));
    });

    test('건너뛰기: 고정 일정이면 원래 간격 날짜', () {
      final r = calculateNextDueAfterSkip(
        ruleType: RuleType.everyNDays,
        ruleInterval: 7,
        startDate: start,
        fixedSchedule: true,
        dueDate: d(2026, 1, 8),
      );
      expect(r, d(2026, 1, 15));
    });

    test('건너뛰기: 매주 N요일은 다음 지정 요일', () {
      final r = calculateNextDueAfterSkip(
        ruleType: RuleType.weekly,
        ruleWeekdays: [DateTime.monday, DateTime.thursday],
        startDate: start,
        dueDate: d(2026, 1, 8), // 목
      );
      expect(r, d(2026, 1, 12));
    });
  });

  group('overdueDays', () {
    test('예정일이 지났으면 지난 일수', () {
      expect(overdueDays(d(2026, 1, 10), d(2026, 1, 13)), 3);
    });

    test('오늘이 예정일이거나 아직 안 지났으면 0', () {
      expect(overdueDays(d(2026, 1, 10), d(2026, 1, 10)), 0);
      expect(overdueDays(d(2026, 1, 10), d(2026, 1, 9)), 0);
    });

    test('월·연도를 넘겨도 일수가 맞고, 시각이 섞여도 날짜만 비교', () {
      expect(overdueDays(d(2026, 12, 30), DateTime(2027, 1, 2, 23, 0)), 3);
    });
  });

  test('dateOnly: 시·분을 0으로', () {
    expect(dateOnly(DateTime(2026, 5, 6, 13, 45)), d(2026, 5, 6));
  });
}
