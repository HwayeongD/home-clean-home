import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homecleanhome/app.dart';
import 'package:homecleanhome/features/home/home_list.dart';
import 'package:homecleanhome/features/home/home_providers.dart';
import 'package:homecleanhome/features/routine/routine_detail_screen.dart';
import 'package:homecleanhome/features/routine/schedule.dart';
import 'package:homecleanhome/router.dart';
import 'package:homecleanhome/widgets/store_buttons.dart';

/// 2026-12-14 는 월요일.
final today = DateTime(2026, 12, 14);

/// 홈에서 [title]을 눌러 상세로 들어간다.
Future<(ProviderContainer, List<Uri>)> pumpDetail(
  WidgetTester tester,
  String? title, {
  bool opens = true,
  bool throws = false,
  Size size = const Size(390, 1600),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final opened = <Uri>[];
  final container = ProviderContainer(
    overrides: [
      todayProvider.overrideWithValue(today),
      startLocationProvider.overrideWithValue('/home'),
      openUrlProvider.overrideWithValue((url) async {
        opened.add(url);
        if (throws) throw Exception('no app');
        return opens;
      }),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const App()),
  );
  await tester.pumpAndSettle();
  if (title != null) await tap(tester, title);
  return (container, opened);
}

Future<void> tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).first);
  await tester.pumpAndSettle();
}

RoutineDetail detail(ProviderContainer c, String id) =>
    c.read(routineDetailProvider(id))!;

void main() {
  testWidgets('위 영역과 기록이 보이고 뒤로 가면 홈', (tester) async {
    await pumpDetail(tester, '욕실 배수구 청소');

    expect(find.text('욕실 · 2주마다'), findsOneWidget);
    expect(find.text('다음 예정일: 12월 14일'), findsOneWidget);
    expect(find.text('평균 28일마다'), findsOneWidget);
    expect(find.text('11월 30일'), findsOneWidget);
    expect(find.text('건너뜀'), findsOneWidget);
    expect(find.text('바로 구매'), findsNothing);

    await tester.tap(find.byTooltip('뒤로'));
    await tester.pumpAndSettle();
    expect(find.text('오늘 할 일 3개 남았어요'), findsOneWidget);
  });

  testWidgets('완료하면 오늘 완료로 바뀌고 다른 액션은 잠긴다. 다시 누르면 취소', (tester) async {
    final (c, _) = await pumpDetail(tester, '냉장고 정리');

    await tap(tester, '완료');
    expect(find.text('오늘 완료했어요'), findsOneWidget);
    final done = c.read(homeTasksProvider);
    for (final label in ['지난 날짜로 완료', '하루 미루기', '건너뛰기']) {
      await tap(tester, label);
    }
    expect(c.read(homeTasksProvider), same(done));

    await tap(tester, '오늘 완료했어요');
    expect(detail(c, 'fridge').doneToday, isNull);
    expect(find.text('다음 예정일: 12월 12일 · 2일 지났어요'), findsOneWidget);
  });

  testWidgets('완료·미루기·건너뛰기는 되돌릴 수 있다', (tester) async {
    final (c, _) = await pumpDetail(tester, '냉장고 정리');

    for (final label in ['완료', '내일로 미루기', '건너뛰기']) {
      await tap(tester, label);
      await tap(tester, '되돌리기');
      final d = detail(c, 'fridge');
      expect(
        (d.openTask.dueDate, d.history.length),
        (DateTime(2026, 12, 12), 2),
      );
    }
  });

  testWidgets('지난 날짜로 완료: 휠에서 고른 날짜(기본 어제)로 기록한다', (tester) async {
    final (c, _) = await pumpDetail(tester, '냉장고 정리');

    await tap(tester, '지난 날짜로 완료');
    await tester.tap(find.text('완료').last); // 시트의 완료
    await tester.pumpAndSettle();

    expect(detail(c, 'fridge').history.first.doneOn, DateTime(2026, 12, 13));
    expect(find.text('12월 13일에 완료했어요'), findsOneWidget);
  });

  testWidgets('제품 보기 → 상세 → 바로 구매: 링크가 없으면 판매처를 골라 이름 검색', (tester) async {
    final (_, opened) = await pumpDetail(tester, '제품 보기');

    expect(find.text('두 번 이상 완료하면 평균을 알려드려요'), findsOneWidget);
    expect(find.text('아직 기록이 없어요'), findsOneWidget);
    await tap(tester, '바로 구매');
    expect(find.textContaining('제휴'), findsNothing);
    await tap(tester, '네이버');

    expect(opened, [storeSearchUrl(Store.naver, '정수기 필터 교체')]);
  });

  test('판매처 검색 주소', () {
    expect(
      [for (final s in Store.values) '${storeSearchUrl(s, '필터 a')}'],
      [
        'https://www.coupang.com/np/search?q=%ED%95%84%ED%84%B0+a',
        'https://search.shopping.naver.com/search/all?query=%ED%95%84%ED%84%B0+a',
        'https://ohou.se/productions/feed?query=%ED%95%84%ED%84%B0+a',
      ],
    );
  });

  testWidgets('링크를 못 열면 알려준다', (tester) async {
    await pumpDetail(tester, '제품 보기', opens: false);

    await tap(tester, '바로 구매');
    await tap(tester, '쿠팡');

    expect(find.text('링크를 열 수 없어요'), findsOneWidget);
  });

  testWidgets('링크 열기가 오류를 내도 알려준다', (tester) async {
    await pumpDetail(tester, '제품 보기', throws: true);

    await tap(tester, '바로 구매');
    await tap(tester, '쿠팡');

    expect(tester.takeException(), isNull);
    expect(find.text('링크를 열 수 없어요'), findsOneWidget);
  });

  testWidgets('홈의 되돌리기는 상세에 들어가면 사라진다', (tester) async {
    await pumpDetail(tester, null);

    await tester.drag(find.text('냉장고 정리'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('되돌리기'), findsOneWidget);
    await tap(tester, '욕실 배수구 청소');
    await tester.tap(find.byTooltip('뒤로'));
    await tester.pumpAndSettle();

    expect(find.text('되돌리기'), findsNothing);
  });

  testWidgets('다음 예정일이 내년이면 연도를 붙인다', (tester) async {
    await pumpDetail(tester, '제품 보기');

    await tap(tester, '완료');

    expect(find.text('다음 예정일: 2027년 6월 14일'), findsOneWidget);
  });

  testWidgets('등록한 구매 링크가 있으면 바로 연다', (tester) async {
    final (c, opened) = await pumpDetail(tester, null);
    c
        .read(homeTasksProvider.notifier)
        .addRoutine(
          Routine(
            id: 'x',
            title: '샤워기 필터',
            space: '욕실',
            category: RoutineCategory.supply,
            ruleType: RuleType.everyNMonths,
            startDate: today,
            notifyTime: const Duration(hours: 9),
            purchaseUrl: 'https://example.com/filter',
          ),
        );
    c.read(routerProvider).push('/routines/x');
    await tester.pumpAndSettle();

    await tap(tester, '바로 구매');
    expect(opened, [Uri.parse('https://example.com/filter')]);
  });

  testWidgets('390x844, 글자 200%에서도 넘치지 않는다', (tester) async {
    final (c, _) = await pumpDetail(
      tester,
      null,
      size: const Size(390, 844),
      textScale: 2,
    );
    c.read(routerProvider).push('/routines/purifier');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  Future<void> openMenu(WidgetTester tester, String item) async {
    await tester.tap(find.byTooltip('더보기'));
    await tester.pumpAndSettle();
    await tap(tester, item);
  }

  testWidgets('수정: 값이 채워진 화면에서 저장하면 반영되고 기록은 남는다', (tester) async {
    final (c, _) = await pumpDetail(tester, '냉장고 정리');
    final before = detail(c, 'fridge');

    await openMenu(tester, '수정');
    expect(find.text('루틴 수정'), findsOneWidget);
    expect(find.text('템플릿으로 시작하기'), findsNothing);
    expect(find.textContaining('다음 예정일'), findsNothing);
    await tester.enterText(find.byType(TextField).first, '김치냉장고');
    await tap(tester, '루틴 저장');

    final after = detail(c, 'fridge');
    expect(after.routine.title, '김치냉장고');
    // 이름만 바꿨으니 지난 시작일과 예정일은 그대로.
    expect(after.routine.startDate, before.routine.startDate);
    expect(after.openTask.dueDate, before.openTask.dueDate);
    expect(after.history.length, 2);
    expect(find.text('김치냉장고'), findsOneWidget);
    expect(find.text('루틴을 수정했어요'), findsOneWidget);
  });

  testWidgets('수정: 지난 시작일은 휠을 열었다 닫아도 그대로 고를 수 있다', (tester) async {
    final (c, _) = await pumpDetail(tester, '냉장고 정리');
    final start = detail(c, 'fridge').routine.startDate;

    await openMenu(tester, '수정');
    await tap(tester, '시작일');
    await tester.tap(find.text('완료').last);
    await tester.pumpAndSettle();
    await tap(tester, '루틴 저장');

    expect(detail(c, 'fridge').routine.startDate, start);
  });

  testWidgets('삭제: 취소하면 그대로, 확인하면 기록까지 지우고 홈으로', (tester) async {
    final (c, _) = await pumpDetail(tester, '냉장고 정리');

    await openMenu(tester, '삭제');
    expect(find.text('기록도 함께 지워져요'), findsOneWidget);
    await tap(tester, '취소');
    expect(c.read(routineDetailProvider('fridge')), isNotNull);

    await openMenu(tester, '삭제');
    await tester.tap(find.widgetWithText(TextButton, '삭제'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    // 닫히는 동안 '없는 루틴' 화면이 번쩍이지 않는다.
    expect(find.text('없는 루틴이에요'), findsNothing);
    await tester.pumpAndSettle();

    expect(c.read(routineDetailProvider('fridge')), isNull);
    expect(find.text('오늘 할 일 2개 남았어요'), findsOneWidget);
    expect(find.text('냉장고 정리'), findsNothing);
  });

  testWidgets('수정: 이름만 바꾸면 나머지 값은 모두 그대로', (tester) async {
    final (c, _) = await pumpDetail(tester, null);
    c
        .read(homeTasksProvider.notifier)
        .addRoutine(
          Routine(
            id: 'x',
            title: '샤워기 필터',
            space: '주방',
            category: RoutineCategory.supply,
            ruleType: RuleType.everyNMonths,
            ruleInterval: 3,
            startDate: DateTime(2026, 12, 20),
            notifyTime: const Duration(hours: 21, minutes: 30),
            notifyEnabled: false,
            notifyAdvanceDays: 3,
            memo: '규격 A',
            purchaseUrl: 'https://example.com/filter',
          ),
        );
    c.read(routerProvider).push('/routines/x');
    await tester.pumpAndSettle();

    await openMenu(tester, '수정');
    await tester.enterText(find.byType(TextField).first, '새 이름');
    await tap(tester, '루틴 저장');

    final r = detail(c, 'x').routine;
    expect(
      (r.title, r.space, r.category, r.ruleType, r.ruleInterval, r.startDate),
      (
        '새 이름',
        '주방',
        RoutineCategory.supply,
        RuleType.everyNMonths,
        3,
        DateTime(2026, 12, 20),
      ),
    );
    expect(
      (r.notifyEnabled, r.notifyTime, r.notifyAdvanceDays),
      (false, const Duration(hours: 21, minutes: 30), 3),
    );
    expect((r.memo, r.purchaseUrl), ('규격 A', 'https://example.com/filter'));
  });

  testWidgets('더미: 기록 없는 루틴의 주기를 바꿔도 예정일이 과거로 가지 않는다', (tester) async {
    final (c, _) = await pumpDetail(tester, '제품 보기');

    await openMenu(tester, '수정');
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pump();
    await tap(tester, '루틴 저장');

    expect(detail(c, 'purifier').openTask.dueDate, DateTime(2026, 12, 17));
  });
}
