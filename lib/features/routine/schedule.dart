// 다음 예정일 계산 (docs/06-architecture.md 7절). 순수 Dart: "오늘"은 항상 매개변수로 받는다.

/// DB의 routines.ruleType 값과 이름이 같다.
enum RuleType { daily, weekly, everyNDays, everyNWeeks, everyNMonths }

/// 시·분을 0으로 맞춘 로컬 날짜. 날짜만 뜻하는 값은 모두 이걸로 통일한다.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// "오전 9:00" 모양. 등록 화면도 쓴다.
String timeLabel(Duration time) {
  final hour = time.inHours;
  final minute = (time.inMinutes % 60).toString().padLeft(2, '0');
  return '${hour < 12 ? '오전' : '오후'} ${(hour + 11) % 12 + 1}:$minute';
}

// DateTime(y, m, d + n)은 로컬 달력으로 계산해서 일광절약시간에도 안전하다.
DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

// 말일 보정: 1/31 + 1개월 = 2/28(윤년 2/29).
DateTime _addMonths(DateTime d, int n) {
  final first = DateTime(d.year, d.month + n, 1);
  final lastDay = DateTime(first.year, first.month + 1, 0).day;
  return DateTime(first.year, first.month, d.day < lastDay ? d.day : lastDay);
}

int _daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// 다음 태스크의 예정일. 루틴마다 열린 태스크는 1개이고, 닫으면 이 함수로 다음 것을 만든다.
/// [closed]는 마지막으로 닫은 태스크의 원래 예정일(scheduled)과 완료일(done). 없으면 첫 태스크라 [startDate].
/// 건너뛰기는 done에 scheduled를 넣는다(오늘이 아니라 그 회차의 예정일 기준).
/// [ruleWeekdays]는 DateTime.monday(1)~sunday(7).
DateTime calculateNextDue({
  required RuleType ruleType,
  int ruleInterval = 1,
  List<int> ruleWeekdays = const [],
  required DateTime startDate,
  bool fixedSchedule = false,
  ({DateTime scheduled, DateTime done})? closed,
}) {
  final start = dateOnly(startDate);
  if (closed == null) return start;
  // 0 이하 간격이면 고정 일정 탐색이 끝나지 않거나 0으로 나누게 된다. 폼에서도 막지만 여기서도 1로 맞춘다.
  final interval = ruleInterval < 1 ? 1 : ruleInterval;
  var from = dateOnly(closed.done);
  // 매주·고정 일정은 달력이 기준이라, 일찍 끝냈으면 그 태스크의 예정일 다음부터 센다.
  final scheduled = dateOnly(closed.scheduled);
  if ((ruleType == RuleType.weekly || fixedSchedule) &&
      scheduled.isAfter(from)) {
    from = scheduled;
  }

  if (ruleType == RuleType.weekly) {
    // assumption: 매주는 ruleInterval을 무시한다(N주마다는 everyNWeeks). 요일이 비면 시작일의 요일.
    final days = ruleWeekdays.isEmpty ? [start.weekday] : ruleWeekdays;
    // 시작일보다 앞서지 않게, 그 전이면 시작일 당일부터 찾는다.
    if (from.isBefore(start)) from = _addDays(start, -1);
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
    final next = isMonths ? _addMonths(from, step) : _addDays(from, step);
    // assumption: 시작일 이전에 완료한 기록이어도 다음 예정일이 시작일보다 앞서지 않는다.
    return next.isBefore(start) ? start : next;
  }

  // assumption: 고정 일정은 시작일 + k*간격 중 기준일 이후 첫 날짜. 개월은 매번 시작일에서 더해 말일 보정이 누적되지 않게 한다.
  if (!isMonths) {
    final diff = _daysBetween(start, from);
    return diff < 0 ? start : _addDays(start, (diff ~/ step + 1) * step);
  }
  // shortcut: 개월 고정은 한 달씩 반복 탐색, 수백 번 넘게 밀린 기록이면 느려질 수 있음(실사용 범위 밖)
  var c = start;
  for (var k = 1; !c.isAfter(from); k++) {
    c = _addMonths(start, k * step);
  }
  return c;
}

/// 등록 화면의 "다음 예정일" 미리보기: 시작일부터 [count]회차. 매번 제날짜에 완료한다고 가정한다.
/// 등록 화면에 매주 N요일·고정 일정이 없어 그 옵션은 받지 않는다(필요해지면 calculateNextDue처럼 추가).
List<DateTime> previewDueDates({
  required RuleType ruleType,
  int ruleInterval = 1,
  required DateTime startDate,
  int count = 3,
}) {
  final dates = <DateTime>[];
  for (var i = 0; i < count; i++) {
    final prev = dates.isEmpty ? null : dates.last;
    dates.add(
      calculateNextDue(
        ruleType: ruleType,
        ruleInterval: ruleInterval,
        startDate: startDate,
        closed: prev == null ? null : (scheduled: prev, done: prev),
      ),
    );
  }
  return dates;
}

/// 내일로 미루기: 열린 태스크의 날짜만 옮긴다. 밀린 일도 내일이 되도록 예정일과 [today] 중 늦은 날 + 1일.
/// 태스크의 원래 예정일은 그대로라 다음 태스크 계산에는 영향이 없다.
DateTime postponeDue(DateTime dueDate, DateTime today) {
  final due = dateOnly(dueDate);
  final now = dateOnly(today);
  return _addDays(due.isAfter(now) ? due : now, 1);
}

/// 할 때 된 일: 예정일이 지난 일수. 아직이거나 당일이면 0.
int overdueDays(DateTime nextDueDate, DateTime today) {
  final n = _daysBetween(dateOnly(nextDueDate), dateOnly(today));
  return n > 0 ? n : 0;
}
