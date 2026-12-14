import 'package:flutter_test/flutter_test.dart';
import 'package:homecleanhome/features/routine/schedule.dart';

DateTime d(int y, int m, int day) => DateTime(y, m, day);

/// 시작 2026-01-01(목). [done]을 주면 [scheduled] 태스크를 그날 닫은 뒤의 다음 예정일.
/// [scheduled]를 생략하면 제날짜에 닫은 것으로 본다.
DateTime next(
  RuleType type, {
  int interval = 1,
  List<int> weekdays = const [],
  DateTime? start,
  DateTime? scheduled,
  DateTime? done,
  bool fixed = false,
}) => calculateNextDue(
  ruleType: type,
  ruleInterval: interval,
  ruleWeekdays: weekdays,
  startDate: start ?? d(2026, 1, 1),
  fixedSchedule: fixed,
  closed: done == null ? null : (scheduled: scheduled ?? done, done: done),
);

void main() {
  group('첫 태스크', () {
    test('기록 없음: 시작일 (매주 규칙에서 시작일이 지정 요일이 아니어도)', () {
      expect(next(RuleType.everyNDays, interval: 7), d(2026, 1, 1));
      expect(next(RuleType.weekly, weekdays: [DateTime.friday]), d(2026, 1, 1));
    });
  });

  group('완료 기준', () {
    test('매일 (간격 값은 무시)', () {
      expect(next(RuleType.daily, done: d(2026, 1, 5)), d(2026, 1, 6));
      for (final fixed in [false, true]) {
        expect(
          next(RuleType.daily, interval: 5, done: d(2026, 1, 5), fixed: fixed),
          d(2026, 1, 6),
        );
      }
    });

    test('N일마다: 제때 완료', () {
      expect(
        next(RuleType.everyNDays, interval: 7, done: d(2026, 1, 8)),
        d(2026, 1, 15),
      );
    });

    test('N일마다: 늦게 완료하면 그만큼 밀림', () {
      expect(
        next(
          RuleType.everyNDays,
          interval: 7,
          scheduled: d(2026, 1, 8),
          done: d(2026, 1, 11),
        ),
        d(2026, 1, 18),
      );
    });

    test('N일마다: 일찍 완료하면 완료일부터', () {
      expect(
        next(
          RuleType.everyNDays,
          interval: 7,
          scheduled: d(2026, 1, 8),
          done: d(2026, 1, 7),
        ),
        d(2026, 1, 14),
      );
    });

    test('지난 날짜로 완료(시각이 섞여도 날짜만)', () {
      expect(
        next(
          RuleType.everyNDays,
          interval: 3,
          scheduled: d(2026, 1, 8),
          done: DateTime(2026, 1, 3, 23, 59),
        ),
        d(2026, 1, 6),
      );
    });

    test('시작일보다 앞선 날짜로 완료해도 예정일은 시작일 이후', () {
      expect(
        next(RuleType.everyNDays, interval: 3, done: d(2025, 12, 25)),
        d(2026, 1, 1),
      );
    });

    test('N주마다', () {
      expect(
        next(RuleType.everyNWeeks, interval: 2, done: d(2026, 1, 5)),
        d(2026, 1, 19),
      );
    });

    test('연말 넘김: 12/20 + 2주', () {
      expect(
        next(RuleType.everyNWeeks, interval: 2, done: d(2026, 12, 20)),
        d(2027, 1, 3),
      );
    });

    test('N개월마다: 1/31 + 1개월은 2/28', () {
      expect(next(RuleType.everyNMonths, done: d(2026, 1, 31)), d(2026, 2, 28));
    });

    test('N개월마다: 윤년은 2/29', () {
      expect(next(RuleType.everyNMonths, done: d(2028, 1, 31)), d(2028, 2, 29));
    });

    test('N개월마다: 연도 넘김', () {
      expect(
        next(RuleType.everyNMonths, interval: 3, done: d(2026, 11, 30)),
        d(2027, 2, 28),
      );
    });
  });

  group('매주 N요일', () {
    test('같은 요일에 완료하면 다음 지정 요일', () {
      // 2026-01-05는 월요일
      expect(
        next(
          RuleType.weekly,
          weekdays: [DateTime.monday, DateTime.friday],
          done: d(2026, 1, 5),
        ),
        d(2026, 1, 9),
      );
      expect(
        next(RuleType.weekly, weekdays: [DateTime.monday], done: d(2026, 1, 5)),
        d(2026, 1, 12),
      );
    });

    test('늦게 완료(다른 요일)하면 완료일 이후 첫 지정 요일', () {
      expect(
        next(
          RuleType.weekly,
          weekdays: [DateTime.monday],
          scheduled: d(2026, 1, 5),
          done: d(2026, 1, 21),
        ),
        d(2026, 1, 26),
      );
    });

    test('월요일 태스크를 일요일에 끝내면 그 태스크가 끝난 것: 다음 월요일', () {
      for (final fixed in [false, true]) {
        expect(
          next(
            RuleType.weekly,
            weekdays: [DateTime.monday],
            scheduled: d(2026, 1, 12),
            done: d(2026, 1, 11),
            fixed: fixed,
          ),
          d(2026, 1, 19),
        );
      }
    });

    test('요일 미지정이면 시작일 요일', () {
      expect(next(RuleType.weekly, done: d(2026, 1, 3)), d(2026, 1, 8));
    });

    test('시작일 이전에 완료하면 시작일 이후 첫 지정 요일', () {
      expect(
        next(
          RuleType.weekly,
          weekdays: [DateTime.monday],
          done: d(2025, 12, 25),
        ),
        d(2026, 1, 5),
      );
      // 시작일(목)이 지정 요일이면 당일
      expect(
        next(
          RuleType.weekly,
          weekdays: [DateTime.thursday],
          done: d(2025, 12, 25),
        ),
        d(2026, 1, 1),
      );
      expect(
        next(
          RuleType.weekly,
          weekdays: [DateTime.thursday],
          done: d(2026, 1, 1),
        ),
        d(2026, 1, 8),
      );
    });
  });

  group('고정 일정', () {
    DateTime every7(DateTime scheduled, DateTime done) => next(
      RuleType.everyNDays,
      interval: 7,
      scheduled: scheduled,
      done: done,
      fixed: true,
    );

    test('늦게 완료해도 원래 간격 유지', () {
      expect(every7(d(2026, 1, 8), d(2026, 1, 11)), d(2026, 1, 15));
      expect(every7(d(2026, 1, 8), d(2026, 1, 20)), d(2026, 1, 22));
    });

    test('첫 태스크를 시작일에 끝내면 시작일이 아니라 다음 간격 날짜', () {
      expect(every7(d(2026, 1, 1), d(2026, 1, 1)), d(2026, 1, 8));
    });

    test('N개월마다: 간격 3개월', () {
      expect(
        next(
          RuleType.everyNMonths,
          interval: 3,
          start: d(2026, 1, 31),
          done: d(2026, 2, 1),
          fixed: true,
        ),
        d(2026, 4, 30),
      );
    });

    test('예정일 당일 완료는 다음 간격 날짜', () {
      expect(every7(d(2026, 1, 8), d(2026, 1, 8)), d(2026, 1, 15));
    });

    test('일찍 끝내면 그 태스크가 끝난 것: 다음 간격 날짜', () {
      expect(every7(d(2026, 1, 8), d(2026, 1, 7)), d(2026, 1, 15));
    });

    test('시작일 이전 완료는 시작일', () {
      expect(every7(d(2025, 12, 25), d(2025, 12, 25)), d(2026, 1, 1));
      // 간격의 배수가 아닌 날짜(3일 전)도 시작일이어야 한다.
      expect(every7(d(2025, 12, 29), d(2025, 12, 29)), d(2026, 1, 1));
    });

    test('N주마다', () {
      expect(
        next(
          RuleType.everyNWeeks,
          interval: 2,
          done: d(2026, 1, 20),
          fixed: true,
        ),
        d(2026, 1, 29),
      );
    });

    test('N개월마다: 말일 보정이 누적되지 않음', () {
      DateTime monthly(DateTime done) => next(
        RuleType.everyNMonths,
        start: d(2026, 1, 31),
        done: done,
        fixed: true,
      );
      expect(monthly(d(2026, 2, 1)), d(2026, 2, 28));
      expect(monthly(d(2026, 2, 28)), d(2026, 3, 31));
      // 2/28 태스크를 2/27에 끝내도 다음은 3/31
      expect(
        next(
          RuleType.everyNMonths,
          start: d(2026, 1, 31),
          scheduled: d(2026, 2, 28),
          done: d(2026, 2, 27),
          fixed: true,
        ),
        d(2026, 3, 31),
      );
    });
  });

  // DST가 있는 시간대에서만 의미가 있다: `TZ=America/New_York flutter test` (CI가 이렇게 돌린다, .github/workflows/ci.yml).
  // 한국 시간대에서는 항상 통과한다.
  test('DST 시작(3/8)·종료(11/1) 구간을 지나도 날짜가 어긋나지 않음', () {
    expect(
      next(RuleType.everyNDays, interval: 3, done: d(2026, 3, 7)),
      d(2026, 3, 10),
    );
    expect(
      next(RuleType.everyNDays, interval: 3, done: d(2026, 10, 30)),
      d(2026, 11, 2),
    );
    expect(
      next(RuleType.everyNWeeks, done: d(2026, 3, 5), fixed: true),
      d(2026, 3, 12),
    );
    // 시작일(겨울)부터의 일수를 세는 곳: 로컬 시각 차이로 세면 하루가 모자라 같은 날이 다시 나온다.
    expect(
      next(RuleType.everyNDays, interval: 7, done: d(2026, 3, 12), fixed: true),
      d(2026, 3, 19),
    );
    expect(overdueDays(d(2026, 3, 7), d(2026, 3, 9)), 2);
  });

  test('간격이 0 이하여도 멈추지 않고 정확히 1로 계산', () {
    // 1/10에 완료. 완료 기준은 1/10 + 1, 고정 일정은 시작일 1/1 + k*1 중 1/10 이후 첫 날짜.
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
        expect(
          next(
            entry.key.$1,
            interval: interval,
            done: d(2026, 1, 10),
            fixed: entry.key.$2,
          ),
          entry.value,
          reason: '${entry.key} interval=$interval',
        );
      }
    }
  });

  group('건너뛰기: done에 scheduled를 넣는다', () {
    test('완료 기준: 건너뛴 회차의 예정일 + 간격', () {
      expect(
        next(
          RuleType.everyNDays,
          interval: 7,
          scheduled: d(2026, 1, 8),
          done: d(2026, 1, 8),
        ),
        d(2026, 1, 15),
      );
    });

    test('매주: 그 회차 다음 요일', () {
      expect(
        next(
          RuleType.weekly,
          weekdays: [DateTime.monday],
          done: d(2026, 1, 12),
        ),
        d(2026, 1, 19),
      );
    });
  });

  group('미루기', () {
    test('당일에 미루면 다음 날', () {
      expect(postponeDue(d(2026, 1, 31), d(2026, 1, 31)), d(2026, 2, 1));
    });

    test('밀린 일은 원래 예정일이 아니라 내일로', () {
      expect(postponeDue(d(2026, 1, 1), d(2026, 1, 10)), d(2026, 1, 11));
    });

    test('아직 안 된 일은 예정일 다음 날', () {
      expect(postponeDue(d(2026, 1, 20), d(2026, 1, 10)), d(2026, 1, 21));
    });

    test('고정 일정: 미룬 날 완료해도 원래 간격 (원래 예정일 1/8, 1/9에 완료 → 1/15)', () {
      expect(
        next(
          RuleType.everyNDays,
          interval: 7,
          scheduled: d(2026, 1, 8),
          done: postponeDue(d(2026, 1, 8), d(2026, 1, 8)),
          fixed: true,
        ),
        d(2026, 1, 15),
      );
    });
  });

  group('할 때 된 일', () {
    test('지난 일수', () {
      expect(overdueDays(d(2026, 1, 1), d(2026, 1, 4)), 3);
    });

    test('당일이나 미래는 0', () {
      expect(overdueDays(d(2026, 1, 4), d(2026, 1, 4)), 0);
      expect(overdueDays(d(2026, 1, 5), d(2026, 1, 4)), 0);
    });

    test('월·연도를 넘겨도 정확', () {
      expect(overdueDays(d(2026, 12, 30), d(2027, 1, 2)), 3);
    });
  });

  test('dateOnly는 시·분을 0으로', () {
    expect(dateOnly(DateTime(2026, 3, 4, 13, 45)), d(2026, 3, 4));
  });

  group('다음 예정일 미리보기', () {
    List<DateTime> preview(
      RuleType type, {
      int interval = 1,
      List<int> weekdays = const [],
      required DateTime start,
      int count = 3,
    }) => previewDueDates(
      ruleType: type,
      ruleInterval: interval,
      ruleWeekdays: weekdays,
      startDate: start,
      count: count,
    );

    test('시작일이 첫 회차 (시각은 버림)', () {
      expect(
        preview(
          RuleType.everyNDays,
          interval: 7,
          start: DateTime(2026, 12, 17, 15, 30),
        ),
        [d(2026, 12, 17), d(2026, 12, 24), d(2026, 12, 31)],
      );
    });

    test('N주마다: 연말 넘김 (화면 시안의 예시)', () {
      expect(
        preview(RuleType.everyNWeeks, interval: 2, start: d(2026, 12, 17)),
        [d(2026, 12, 17), d(2026, 12, 31), d(2027, 1, 14)],
      );
    });

    test('N개월마다: 말일 보정은 완료 기준이라 이어진다 (1/31 → 2/28 → 3/28)', () {
      expect(
        preview(RuleType.everyNMonths, interval: 1, start: d(2027, 1, 31)),
        [d(2027, 1, 31), d(2027, 2, 28), d(2027, 3, 28)],
      );
    });

    test('N개월마다: 6개월', () {
      expect(
        preview(RuleType.everyNMonths, interval: 6, start: d(2026, 12, 14)),
        [d(2026, 12, 14), d(2027, 6, 14), d(2027, 12, 14)],
      );
    });

    test('매일', () {
      expect(preview(RuleType.daily, start: d(2026, 12, 31)), [
        d(2026, 12, 31),
        d(2027, 1, 1),
        d(2027, 1, 2),
      ]);
    });

    test('매주 N요일: 시작일이 지정 요일이 아니어도 첫 회차는 시작일', () {
      // 2026-12-14 월요일, 수·금
      expect(
        preview(
          RuleType.weekly,
          weekdays: [DateTime.wednesday, DateTime.friday],
          start: d(2026, 12, 14),
        ),
        [d(2026, 12, 14), d(2026, 12, 16), d(2026, 12, 18)],
      );
    });

    test('회차 수를 바꿀 수 있다', () {
      expect(preview(RuleType.daily, start: d(2026, 1, 1), count: 1), [
        d(2026, 1, 1),
      ]);
      expect(preview(RuleType.daily, start: d(2026, 1, 1), count: 0), isEmpty);
    });
  });
}
