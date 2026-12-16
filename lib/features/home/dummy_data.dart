// DB 연결 후 삭제. 날짜는 모두 오늘 기준이라 언제 실행해도 같은 모습이다.
import 'package:homecleanhome/features/home/home_list.dart';
import 'package:homecleanhome/features/routine/schedule.dart';

const dummySpaces = ['욕실', '주방', '거실', '침실'];

List<RoutineTask> dummyTasks(DateTime today) {
  DateTime day(int offset) =>
      DateTime(today.year, today.month, today.day + offset);

  List<RoutineTask> task(
    String id,
    String title,
    String space,
    RuleType ruleType,
    int interval, {
    required int due,
    RoutineCategory category = RoutineCategory.cleaning,
    int hour = 9,
    bool doneToday = false,
    // 과거 회차(오래된 것부터): 며칠 전/후인지와 건너뛰었는지.
    List<({int at, bool skipped})> past = const [],
  }) {
    final routine = Routine(
      id: id,
      title: title,
      space: space,
      category: category,
      ruleType: ruleType,
      ruleInterval: interval,
      // 기록이 없으면 첫 회차라 시작일 = 예정일.
      startDate: day(past.isEmpty ? due : past.first.at),
      notifyTime: Duration(hours: hour),
    );
    return [
      for (final (i, p) in past.indexed)
        RoutineTask(
          id: '$id#$i',
          routine: routine,
          scheduledDate: day(p.at),
          dueDate: day(p.at),
          status: p.skipped ? TaskStatus.skipped : TaskStatus.done,
          doneOn: p.skipped ? null : day(p.at),
        ),
      RoutineTask(
        id: '$id#${past.length}',
        routine: routine,
        scheduledDate: day(due),
        dueDate: day(due),
        status: doneToday ? TaskStatus.done : TaskStatus.pending,
        doneOn: doneToday ? today : null,
      ),
    ];
  }

  final laundry = task(
    'laundry',
    '침구 세탁',
    '침실',
    RuleType.everyNWeeks,
    1,
    due: 0,
    hour: 21,
    doneToday: true,
  ).single;

  return [
    ...task(
      'fridge',
      '냉장고 정리',
      '주방',
      RuleType.everyNWeeks,
      2,
      due: -2,
      past: [(at: -30, skipped: false), (at: -16, skipped: false)],
    ),
    ...task(
      'drain',
      '욕실 배수구 청소',
      '욕실',
      RuleType.everyNWeeks,
      2,
      due: 0,
      hour: 20,
      past: [
        (at: -42, skipped: false),
        (at: -28, skipped: true),
        (at: -14, skipped: false),
      ],
    ),
    ...task(
      'monstera',
      '몬스테라 물 주기',
      '거실',
      RuleType.everyNDays,
      7,
      due: 0,
      category: RoutineCategory.plant,
      past: [
        (at: -21, skipped: false),
        (at: -14, skipped: false),
        (at: -7, skipped: false),
      ],
    ),
    laundry,
    // 침구 세탁을 끝냈으니 다음 회차가 열려 있다.
    RoutineTask(
      id: 'laundry#1',
      routine: laundry.routine,
      scheduledDate: day(7),
      dueDate: day(7),
    ),
    ...task(
      'purifier',
      '정수기 필터 교체',
      '주방',
      RuleType.everyNMonths,
      6,
      due: 3,
      category: RoutineCategory.supply,
    ),
    ...task('aircon', '에어컨 필터 청소', '거실', RuleType.everyNMonths, 3, due: 5),
  ];
}
