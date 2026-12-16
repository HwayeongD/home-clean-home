import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homecleanhome/app.dart';
import 'package:homecleanhome/features/home/home_providers.dart';
import 'package:homecleanhome/widgets/primary_button.dart';

final today = DateTime(2026, 12, 14);

Future<ProviderContainer> pump(
  WidgetTester tester, {
  Size size = const Size(390, 1600),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final c = ProviderContainer(
    overrides: [todayProvider.overrideWithValue(today)],
  );
  addTearDown(c.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: c, child: const App()),
  );
  await tester.pumpAndSettle();
  return c;
}

Future<void> tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> back(WidgetTester tester) async {
  await tester.tap(find.byTooltip('뒤로'));
  await tester.pumpAndSettle();
}

Future<void> passIntro(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tap(tester, '다음');
  }
}

bool nextEnabled(WidgetTester tester) =>
    tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed != null;

bool checked(WidgetTester tester, String space) => tester
    .widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, space))
    .value!;

bool on(WidgetTester tester, String title) => tester
    .widget<SwitchListTile>(find.widgetWithText(SwitchListTile, title))
    .value;

Future<void> addSpace(WidgetTester tester, String name) async {
  await tap(tester, '직접 추가');
  await tester.enterText(find.byType(TextField), name);
  await tap(tester, '추가');
}

void main() {
  testWidgets('소개 3장, 건너뛰기는 더미 데이터 홈', (tester) async {
    final c = await pump(tester);
    final before = c.read(homeTasksProvider);

    expect(find.textContaining('주기를'), findsOneWidget);
    await tap(tester, '다음');
    expect(find.textContaining('한 목록에서'), findsOneWidget);
    await back(tester);
    expect(find.textContaining('주기를'), findsOneWidget);

    await tap(tester, '건너뛰기');
    expect(find.text('냉장고 정리'), findsOneWidget);
    expect(c.read(homeTasksProvider), same(before));
  });

  testWidgets('끝까지: 고른 공간·루틴이 홈에 반영', (tester) async {
    final c = await pump(tester);
    await passIntro(tester);
    expect(nextEnabled(tester), isFalse);
    await tap(tester, '원룸');
    await tap(tester, '다음');

    await tester.tap(find.text('현관'));
    await addSpace(tester, ' 서재 ');
    await tap(tester, '다음');

    expect(find.text('현관 바닥 청소'), findsNothing);
    expect(on(tester, '정수기 필터 교체'), isFalse);
    await tap(tester, '정수기 필터 교체');
    await tap(tester, '변기 청소');
    await tap(tester, '시작하기');

    expect(c.read(spacesProvider), ['욕실', '주방', '침실', '서재']);
    final titles = c.read(homeTasksProvider).map((t) => t.routine.title);
    expect(titles, contains('정수기 필터 교체'));
    expect(titles, isNot(contains('변기 청소')));
    expect(titles, isNot(contains('현관 바닥 청소')));
    expect(find.text('욕실 배수구 청소'), findsOneWidget);
  });

  testWidgets('뒤로 가도 선택 유지, 집 형태를 바꾸면 공간 체크만 기본값', (tester) async {
    await pump(tester);
    await passIntro(tester);
    await tap(tester, '원룸');
    await tap(tester, '다음');
    await tap(tester, '욕실');
    await addSpace(tester, '서재');
    await tap(tester, '다음');
    await tap(tester, '냉장고 정리');

    await back(tester);
    await back(tester);
    await tap(tester, '원룸'); // 같은 것을 다시 골라도 그대로
    await tap(tester, '다음');
    expect(checked(tester, '욕실'), isFalse);
    expect(checked(tester, '서재'), isTrue);

    await back(tester);
    await tap(tester, '투룸');
    await tap(tester, '다음');
    expect(checked(tester, '욕실'), isTrue);
    expect(checked(tester, '거실'), isTrue);
    expect(checked(tester, '서재'), isTrue);
    await tap(tester, '다음');
    expect(on(tester, '냉장고 정리'), isFalse);

    // 끈 직접 추가 공간은 집 형태를 바꿔도 다시 켜지지 않는다.
    await back(tester);
    await tap(tester, '서재');
    await back(tester);
    await tap(tester, '3룸 이상');
    await tap(tester, '다음');
    expect(checked(tester, '서재'), isFalse);
    await tap(tester, '다음');

    // 집 형태 → 소개 마지막 장
    await back(tester);
    await back(tester);
    await back(tester);
    expect(find.textContaining('밀려도'), findsOneWidget);
  });

  testWidgets('공간은 1개 이상, 빈 이름·전체는 무시, 기본 루틴이 없으면 안내', (tester) async {
    final c = await pump(tester);
    await passIntro(tester);
    await tap(tester, '원룸');
    await tap(tester, '다음');
    for (final s in ['욕실', '주방', '침실', '현관']) {
      await tap(tester, s);
    }
    expect(nextEnabled(tester), isFalse);
    await addSpace(tester, '  ');
    await addSpace(tester, '전체');
    expect(find.byType(CheckboxListTile), findsNWidgets(7));
    await addSpace(tester, '욕실'); // 있는 이름은 체크만
    expect(find.byType(CheckboxListTile), findsNWidgets(7));
    expect(checked(tester, '욕실'), isTrue);
    await tap(tester, '욕실');
    await addSpace(tester, '서재');
    await tap(tester, '다음');

    expect(find.textContaining('기본 루틴이 없어요'), findsOneWidget);
    await tap(tester, '시작하기');
    expect(c.read(homeTasksProvider), isEmpty);
    expect(c.read(spacesProvider), ['서재']);
  });

  testWidgets('작은 화면·큰 글자에서도 넘치지 않는다', (tester) async {
    await pump(tester, size: const Size(320, 568), textScale: 2);
    await passIntro(tester);
    await tap(tester, '원룸');
    await tap(tester, '다음');
    await tap(tester, '다음');
    expect(tester.takeException(), isNull);
  });

  testWidgets('키보드가 뜬 낮은 화면에서도 공간 추가 창이 넘치지 않는다', (tester) async {
    await pump(tester, size: const Size(640, 360), textScale: 1.3);
    await passIntro(tester);
    await tap(tester, '원룸');
    await tap(tester, '다음');
    await tester.scrollUntilVisible(
      find.text('직접 추가'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tap(tester, '직접 추가');
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('낮은 화면에서 내려간 뒤 넘어가도 제목과 뒤로가 보인다', (tester) async {
    await pump(tester, size: const Size(360, 640), textScale: 1.3);
    await passIntro(tester);
    await tap(tester, '원룸');
    await tap(tester, '다음');
    await tester.drag(
      find.byType(CheckboxListTile).first,
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    await tap(tester, '다음');

    expect(find.byTooltip('뒤로').hitTestable(), findsOneWidget);
    expect(find.text('기본 루틴을 골라 주세요').hitTestable(), findsOneWidget);
  });

  testWidgets('안드로이드 뒤로 버튼은 앱을 닫지 않고 이전 단계로', (tester) async {
    await pump(tester);
    await passIntro(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.textContaining('밀려도'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.textContaining('한 목록에서'), findsOneWidget);
  });
}
