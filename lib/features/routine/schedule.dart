// 다음 예정일 계산 (docs/06-architecture.md 7절). 순수 Dart: "오늘"은 항상 매개변수로 받는다.

/// DB의 routines.ruleType 값과 이름이 같다.
enum RuleType { daily, weekly, everyNDays, everyNWeeks, everyNMonths }

/// 시·분을 0으로 맞춘 로컬 날짜. 날짜만 뜻하는 값은 모두 이걸로 통일한다.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

// DateTime(y, m, d + n)은 로컬 달력으로 계산해서 일광절약시간에도 안전하다.
DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

// 말일 보정: 1/31 + 1개월 = 2/28(윤년 2/29).
DateTime _addMonths(DateTime d, int n) {
  final first = DateTime(d.year, d.month + n, 1);
  final lastDay = DateTime(first.year, first.month + 1, 0).day;
  return DateTime(first.year, first.month, d.day < lastDay ? d.day : lastDay);
}

int _daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(
      b.year,
      b.month,
      b.day,
    ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// 다음 예정일. [lastDoneDate]가 없으면 [startDate].
/// [ruleWeekdays]는 DateTime.monday(1)~sunday(7).
/// [dueDate]는 [lastDoneDate] 때 완료한 회차의 원래 예정일(routine_logs.dueDate). 고정 일정이면 넘겨야 한다.
/// 저장된 nextDueDate를 넘기면 안 된다(이미 다음 회차라서 한 회차를 건너뛴다).
DateTime calculateNextDue({
  required RuleType ruleType,
  int ruleInterval = 1,
  List<int> ruleWeekdays = const [],
  required DateTime startDate,
  DateTime? lastDoneDate,
  bool fixedSchedule = false,
  DateTime? dueDate,
}) {
  final start = dateOnly(startDate);
  if (lastDoneDate == null) return start;
  // 0 이하 간격이면 고정 일정 탐색이 끝나지 않거나 0으로 나누게 된다. 폼에서도 막지만 여기서도 1로 맞춘다.
  final interval = ruleInterval < 1 ? 1 : ruleInterval;
  var last = dateOnly(lastDoneDate);
  // 고정 일정에서 예정일보다 일찍 끝내면 그 회차는 끝낸 것으로 본다(바로 다음 날 다시 뜨지 않게).
  if (fixedSchedule && dueDate != null && dateOnly(dueDate).isAfter(last)) {
    last = dateOnly(dueDate);
  }

  if (ruleType == RuleType.weekly) {
    // assumption: 매주는 ruleInterval을 무시한다(N주마다는 everyNWeeks). 요일이 비면 시작일의 요일.
    final days = ruleWeekdays.isEmpty ? [start.weekday] : ruleWeekdays;
    // 시작일 이전에 완료한 기록이면 시작일 당일부터 찾는다(다른 규칙처럼 시작일보다 앞서지 않게).
    final from = last.isBefore(start) ? _addDays(start, -1) : last;
    for (var i = 1; i <= 7; i++) {
      final c = _addDays(from, i);
      if (days.contains(c.weekday)) return c;
    }
    return _addDays(from, 7); // 잘못된 요일 값만 들어온 경우의 안전장치
  }

  final isMonths = ruleType == RuleType.everyNMonths;
  final step = switch (ruleType) {
    RuleType.everyNDays => interval,
    RuleType.everyNWeeks => interval * 7,
    _ => isMonths ? interval : 1, // daily
  };

  if (!fixedSchedule) {
    final next = isMonths ? _addMonths(last, step) : _addDays(last, step);
    // assumption: 시작일 이전에 완료한 기록이어도 다음 예정일이 시작일보다 앞서지 않는다(고정 일정과 같은 동작).
    return next.isBefore(start) ? start : next;
  }

  // assumption: 고정 일정은 시작일 + k*간격 중 완료일 이후 첫 날짜. 개월은 매번 시작일에서 더해 말일 보정이 누적되지 않게 한다.
  if (!isMonths) {
    final diff = _daysBetween(start, last);
    return diff < 0 ? start : _addDays(start, (diff ~/ step + 1) * step);
  }
  // shortcut: 개월 고정은 한 달씩 반복 탐색, 수백 번 넘게 밀린 기록이면 느려질 수 있음(실사용 범위 밖)
  var c = start;
  for (var k = 1; !c.isAfter(last); k++) {
    c = _addMonths(start, k * step);
  }
  return c;
}

/// 내일로 미루기: 이번 회차만. 밀린 일도 내일이 되도록 예정일과 [today] 중 늦은 날 + 1일.
/// 다음 회차는 완료일(또는 고정 간격)로 다시 계산되므로 영향 없다.
DateTime postponeDue(DateTime dueDate, DateTime today) {
  final due = dateOnly(dueDate);
  final now = dateOnly(today);
  return _addDays(due.isAfter(now) ? due : now, 1);
}

/// 건너뛰기: 완료 기록 없이 다음 회차로.
// 오늘이 아니라 건너뛴 회차의 예정일([dueDate]) 기준(docs/06 7절). 미룬 회차라면 미루기 전 원래 예정일을 넘길 것.
DateTime calculateNextDueAfterSkip({
  required RuleType ruleType,
  int ruleInterval = 1,
  List<int> ruleWeekdays = const [],
  required DateTime startDate,
  bool fixedSchedule = false,
  required DateTime dueDate,
}) => calculateNextDue(
  ruleType: ruleType,
  ruleInterval: ruleInterval,
  ruleWeekdays: ruleWeekdays,
  startDate: startDate,
  lastDoneDate: dueDate,
  fixedSchedule: fixedSchedule,
);

/// 할 때 된 일: 예정일이 지난 일수. 아직이거나 당일이면 0.
int overdueDays(DateTime nextDueDate, DateTime today) {
  final n = _daysBetween(dateOnly(nextDueDate), dateOnly(today));
  return n > 0 ? n : 0;
}
