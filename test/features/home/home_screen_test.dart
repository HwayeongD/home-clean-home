import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homecleanhome/widgets/completion_burst.dart';
import 'package:homecleanhome/widgets/empty_illustration.dart';

import 'package:homecleanhome/features/home/home_list.dart';
import 'package:homecleanhome/features/home/home_providers.dart';
import 'package:homecleanhome/features/home/home_screen.dart';
import 'package:homecleanhome/features/routine/schedule.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_theme.dart';
import 'package:homecleanhome/widgets/check_circle.dart';

/// 2026-12-14 는 월요일.
final today = DateTime(2026, 12, 14);

Future<ProviderContainer> pumpHome(
  WidgetTester tester, {
  // 화면 문서의 기준 기기(390x844)보다 길게 잡아 모든 행이 한 번에 만들어지게 한다.
  Size size = const Size(390, 1600),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [todayProvider.overrideWithValue(today)],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const HomeScreen(),
      ),
    ),
  );
  return container;
}

Finder check(String title) => find.byWidgetPredicate(
  (w) => w is CheckCircle && w.label == title,
  description: 'CheckCircle($title)',
);

void main() {
  testWidgets('날짜, 제목, 진행, 세 묶음과 오른쪽 보조 정보가 보인다', (tester) async {
    await pumpHome(tester);

    expect(find.text('12월 14일 월요일'), findsOneWidget);
    expect(find.text('오늘 할 일 3개 남았어요'), findsOneWidget);
    expect(find.text('4개 중 1개 완료'), findsOneWidget);
    for (final title in ['할 때 된 일', '오늘', '다가오는 일']) {
      expect(find.text(title), findsOneWidget);
    }
    expect(find.text('2일 지났어요'), findsOneWidget);
    expect(find.text('오후 8:00'), findsOneWidget);
    expect(find.text('오전 9:00'), findsOneWidget);
    expect(find.text('D-3'), findsOneWidget);
    expect(find.text('제품 보기'), findsOneWidget); // 소모품(정수기)만
  });

  testWidgets('체크하면 완료, 다시 누르면 취소. 다 끝내면 제목이 바뀐다', (tester) async {
    await pumpHome(tester);

    await tester.tap(check('냉장고 정리'));
    await tester.pump();
    expect(find.text('오늘 할 일 2개 남았어요'), findsOneWidget);
    expect(find.text('2일 지났어요'), findsNothing);

    await tester.tap(check('냉장고 정리'));
    await tester.pump();
    expect(find.text('오늘 할 일 3개 남았어요'), findsOneWidget);

    for (final title in ['냉장고 정리', '몬스테라 물 주기']) {
      await tester.tap(check(title));
      await tester.pump();
    }
    final before = tester.getTopLeft(find.text('욕실 배수구 청소'));
    await tester.tap(check('욕실 배수구 청소'));
    await tester.pump();
    expect(find.text('오늘 할 일을 다 했어요'), findsOneWidget);
    // 일러스트 때문에 방금 체크한 행이 밀려나지 않는다.
    expect(tester.getTopLeft(find.text('욕실 배수구 청소')), before);
    expect(find.byType(EmptyIllustration, skipOffstage: false), findsOneWidget);
    // 마지막으로 체크한 행의 완료 모션은 이어진다.
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is BubblePainter,
      ),
      findsWidgets,
    );
  });

  testWidgets('왼쪽으로 밀면 미루기, 되돌리기', (tester) async {
    await pumpHome(tester);

    await tester.drag(find.text('냉장고 정리'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('내일로 미뤘어요'), findsOneWidget);
    expect(find.text('할 때 된 일'), findsNothing); // 빈 묶음은 제목까지 숨김
    expect(find.text('오늘 할 일 2개 남았어요'), findsOneWidget);

    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(find.text('할 때 된 일'), findsOneWidget);
    expect(find.text('오늘 할 일 3개 남았어요'), findsOneWidget);
  });

  testWidgets('오른쪽으로 밀면 건너뛰기, 되돌리기', (tester) async {
    await pumpHome(tester);

    await tester.drag(find.text('냉장고 정리'), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(find.text('건너뛰었어요'), findsOneWidget);
    expect(find.text('3개 중 1개 완료'), findsOneWidget);

    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(find.text('4개 중 1개 완료'), findsOneWidget);
  });

  testWidgets('체크한 행과 다가오는 일은 밀리지 않는다', (tester) async {
    final container = await pumpHome(tester);
    final before = container.read(homeTasksProvider);

    for (final title in ['침구 세탁', '정수기 필터 교체']) {
      await tester.drag(find.text(title).first, const Offset(-300, 0));
      await tester.pumpAndSettle();
    }

    expect(container.read(homeTasksProvider), same(before));
  });

  testWidgets('공간 칩은 목록만 거른다. 보여줄 것이 없으면 안내 문구', (tester) async {
    final container = await pumpHome(tester);

    await tester.tap(find.text('욕실').first);
    await tester.pumpAndSettle();
    expect(find.text('냉장고 정리'), findsNothing);
    expect(find.text('욕실 배수구 청소'), findsOneWidget);
    expect(find.text('오늘 할 일 3개 남았어요'), findsOneWidget);

    // 욕실의 하나뿐인 태스크를 건너뛰면 다음은 2주 뒤라 보여줄 것이 없다.
    container.read(homeTasksProvider.notifier).skip('drain#3');
    await tester.pumpAndSettle();
    expect(find.text('지금은 할 일이 없어요'), findsOneWidget);
    expect(find.byType(EmptyIllustration), findsNothing);
  });

  testWidgets('처음부터 할 일이 없으면 진행 바를 숨긴다', (tester) async {
    final container = await pumpHome(tester);
    final tasks = container.read(homeTasksProvider.notifier);
    final list = container.read(homeListProvider);
    for (final t in [...list.overdue, ...list.today]) {
      if (t.doneOn == null) {
        tasks.postpone(t.id);
      } else {
        tasks.toggleDone(t.id); // 오늘 완료해 둔 것은 취소한 뒤 미룬다
        tasks.postpone(t.id);
      }
    }
    await tester.pumpAndSettle();

    expect(find.text('오늘은 할 일이 없어요'), findsOneWidget);
    expect(find.textContaining('완료'), findsNothing);
  });

  testWidgets('글자를 아주 크게 해도 넘치지 않고 목록이 남는다', (tester) async {
    await pumpHome(tester, size: const Size(360, 640), textScale: 3);

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(ListView)).height, greaterThan(0));
  });

  testWidgets('글자 크기 200%에서 D-day 배지가 한 줄이다', (tester) async {
    await pumpHome(tester, textScale: 2);

    final size = tester.getSize(find.text('D-3'));
    expect(size.width, greaterThan(size.height));
  });

  testWidgets('글자가 아주 크면 오른쪽 정보가 제목 아래로 가고, 버튼 글자가 잘리지 않는다', (tester) async {
    await pumpHome(tester, size: const Size(375, 2400), textScale: 3.12);

    expect(tester.takeException(), isNull);
    final title = tester.getRect(find.text('냉장고 정리'));
    final late = tester.getRect(find.text('2일 지났어요'));
    expect(title.width, greaterThan(200));
    expect(late.top, greaterThanOrEqualTo(title.bottom));

    final label = tester.getRect(find.text('제품 보기'));
    final pill = tester.getRect(
      find
          .ancestor(of: find.text('제품 보기'), matching: find.byType(Container))
          .first,
    );
    expect(label.height, lessThanOrEqualTo(pill.height));
  });

  testWidgets('글자가 아주 커도 공간 칩 글자가 잘리지 않는다', (tester) async {
    await pumpHome(tester, size: const Size(375, 2400), textScale: 3.12);

    final label = find.text('욕실').first;
    final chip = tester.getRect(
      find.ancestor(of: label, matching: find.byType(Container)).first,
    );
    // 고정 높이면 글자 상자까지 눌려서, 칩이 실제로 커졌는지를 본다.
    expect(chip.height, greaterThan(AppSpacing.chipHeight));
  });

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('가로 화면(글자 $scale배): 위 영역이 스크롤돼 올라가고 목록을 볼 수 있다', (
      tester,
    ) async {
      await pumpHome(tester, size: const Size(800, 360), textScale: scale);
      expect(tester.takeException(), isNull);

      await tester.drag(find.byType(NestedScrollView), const Offset(0, -250));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -100));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('12월 14일 월요일').hitTestable(), findsNothing);
      expect(find.byType(CheckCircle).hitTestable(), findsWidgets);
    });
  }

  testWidgets('세로 화면에서는 목록을 올려도 위 영역이 그대로다', (tester) async {
    await pumpHome(tester, size: const Size(390, 700));

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(find.text('12월 14일 월요일').hitTestable(), findsOneWidget);
  });

  testWidgets('세로 → 가로 → 세로로 돌려도 오류가 없다', (tester) async {
    await pumpHome(tester, size: const Size(390, 844));
    await tester.drag(find.byType(ListView), const Offset(0, -100));
    await tester.pumpAndSettle();

    for (final size in const [Size(844, 390), Size(390, 844)]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$size');
      expect(find.byType(ListView), findsOneWidget);
    }
  });

  testWidgets('알림을 끈 루틴은 오늘 행에 시간을 보이지 않는다', (tester) async {
    final container = await pumpHome(tester);
    final tasks = container.read(homeTasksProvider.notifier);
    for (final (id, on) in [('on', true), ('off', false)]) {
      tasks.addRoutine(
        Routine(
          id: id,
          title: '알림 $id',
          space: '현관',
          category: RoutineCategory.etc,
          ruleType: RuleType.daily,
          startDate: today,
          notifyTime: Duration(hours: 7, minutes: on ? 10 : 20),
          notifyEnabled: on,
        ),
      );
    }
    await tester.pumpAndSettle();

    expect(find.text('알림 off'), findsOneWidget);
    expect(find.text('오전 7:10'), findsOneWidget);
    expect(find.text('오전 7:20'), findsNothing);
  });

  testWidgets('루틴이 하나도 없으면 일러스트, 낮은 화면·큰 글자에서도 넘치지 않는다', (tester) async {
    final container = await pumpHome(tester);
    container.read(homeTasksProvider.notifier).replaceAll(const [
      '거실',
    ], const []);
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpAndSettle();

    expect(find.byType(EmptyIllustration), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
