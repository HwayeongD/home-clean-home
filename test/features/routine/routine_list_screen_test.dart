import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homecleanhome/widgets/empty_illustration.dart';

import 'package:homecleanhome/app.dart';
import 'package:homecleanhome/features/home/home_list.dart';
import 'package:homecleanhome/features/home/home_providers.dart';
import 'package:homecleanhome/features/routine/schedule.dart';
import 'package:homecleanhome/router.dart';
import 'package:homecleanhome/widgets/app_tab_bar.dart';
import 'package:homecleanhome/widgets/dday_badge.dart';
import 'package:homecleanhome/widgets/fab.dart';
import 'package:homecleanhome/widgets/segmented_control.dart';

/// 2026-12-14 는 월요일.
final today = DateTime(2026, 12, 14);

/// 앱을 띄우고 루틴 탭으로 간다.
Future<ProviderContainer> pumpList(
  WidgetTester tester, {
  Size size = const Size(390, 1600),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final container = ProviderContainer(
    overrides: [
      todayProvider.overrideWithValue(today),
      startLocationProvider.overrideWithValue('/home'),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const App()),
  );
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(of: find.byType(AppTabBar), matching: find.text('루틴')),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Finder segment(String label) => find.descendant(
  of: find.byType(SegmentedControl),
  matching: find.text(label),
);

double top(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text).last).dy;

void main() {
  testWidgets('공간별 묶음과 예정일 순, D-day', (tester) async {
    await pumpList(tester);

    expect(find.text('루틴 6개를 관리하고 있어요'), findsOneWidget);
    // 주방 묶음: 지난 냉장고(12/12)가 정수기(12/17)보다 위.
    expect(top(tester, '냉장고 정리'), lessThan(top(tester, '정수기 필터 교체')));
    // 묶음은 칩 순서: 욕실 → 주방 → 거실 → 침실.
    expect(top(tester, '욕실 배수구 청소'), lessThan(top(tester, '냉장고 정리')));
    expect(top(tester, '정수기 필터 교체'), lessThan(top(tester, '몬스테라 물 주기')));
    expect(top(tester, '에어컨 필터 청소'), lessThan(top(tester, '침구 세탁')));
    expect(find.text('2일 지났어요'), findsOneWidget);
    expect(find.text('D-3'), findsOneWidget);
    expect(find.text('오늘'), findsNWidgets(2)); // 배수구, 몬스테라
    expect(find.text('D-7'), findsOneWidget); // 오늘 끝낸 침구 세탁의 다음 회차
  });

  testWidgets('카테고리와 공간 필터는 함께 적용되고, 개수는 전체', (tester) async {
    await pumpList(tester);

    await tap(tester, segment('소모품'));
    expect(find.text('정수기 필터 교체'), findsOneWidget);
    expect(find.text('냉장고 정리'), findsNothing);
    expect(find.text('거실'), findsOneWidget); // 칩만. 빈 묶음 제목은 숨긴다

    await tap(tester, find.text('욕실'));
    expect(find.text('조건에 맞는 루틴이 없어요'), findsOneWidget);
    expect(find.text('루틴 6개를 관리하고 있어요'), findsOneWidget);
  });

  testWidgets('목록에서 들어가 삭제하면 목록으로 돌아온다', (tester) async {
    await pumpList(tester);

    await tap(tester, find.text('냉장고 정리'));
    await tap(tester, find.byTooltip('더보기'));
    await tap(tester, find.text('삭제'));
    await tap(tester, find.widgetWithText(TextButton, '삭제'));

    expect(find.text('루틴 5개를 관리하고 있어요'), findsOneWidget);
    expect(find.text('냉장고 정리'), findsNothing);
  });

  testWidgets('추가 버튼은 등록 화면을 연다', (tester) async {
    await pumpList(tester);

    await tap(tester, find.byType(Fab));

    expect(find.text('루틴 추가'), findsOneWidget);
  });

  testWidgets('루틴이 하나도 없으면 제목으로 알려준다', (tester) async {
    final c = await pumpList(tester);
    final tasks = c.read(homeTasksProvider.notifier);

    for (final id in {
      for (final t in c.read(homeTasksProvider)) t.routine.id,
    }) {
      tasks.deleteRoutine(id);
    }
    await tester.pumpAndSettle();

    expect(find.text('아직 루틴이 없어요'), findsOneWidget);
    expect(find.text('조건에 맞는 루틴이 없어요'), findsNothing);
    expect(find.byType(EmptyIllustration), findsOneWidget);
  });

  testWidgets('390x844, 글자 200%에서도 넘치지 않는다', (tester) async {
    await pumpList(tester, size: const Size(390, 844), textScale: 2);

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(DdayBadge).first).width, lessThan(195));
  });

  testWidgets('320 폭, 글자 200%에서도 카테고리 글자가 한 줄', (tester) async {
    await pumpList(tester, size: const Size(320, 844), textScale: 2);

    for (final label in ['전체', '청소', '소모품', '식물', '기타']) {
      final text = tester.renderObject<RenderParagraph>(
        find.descendant(of: segment(label), matching: find.byType(RichText)),
      );
      expect(
        text.getMaxIntrinsicWidth(double.infinity),
        lessThanOrEqualTo(text.size.width + 0.01),
        reason: label,
      );
    }
  });

  testWidgets('320 폭, 글자 310%에서도 지난 일수가 잘리지 않는다', (tester) async {
    final c = await pumpList(tester, size: const Size(320, 1600));
    // 목록 탭에 온 뒤에 키운다(거쳐 가는 홈 화면은 이 테스트의 대상이 아니다).
    tester.platformDispatcher.textScaleFactorTestValue = 3.1;
    c
        .read(homeTasksProvider.notifier)
        .addRoutine(
          Routine(
            id: 'late',
            title: '오래 지난 일',
            space: '욕실',
            category: RoutineCategory.cleaning,
            ruleType: RuleType.everyNDays,
            startDate: DateTime(2026, 12, 2),
            notifyTime: const Duration(hours: 9),
          ),
        );
    await tester.pumpAndSettle();

    expect(find.text('12일 지났어요'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
