import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homecleanhome/features/home/home_providers.dart';
import 'package:homecleanhome/router.dart';
import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_theme.dart';
import 'package:homecleanhome/widgets/app_filter_chip.dart';
import 'package:homecleanhome/widgets/primary_button.dart';

/// 2026-12-14 는 월요일.
final today = DateTime(2026, 12, 14);

/// 앱 전체(홈 + 라우터)를 띄우고 홈의 추가 버튼으로 등록 화면을 연다.
Future<ProviderContainer> pumpCreate(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      todayProvider.overrideWithValue(today),
      startLocationProvider.overrideWithValue('/home'),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: AppTheme.light,
        supportedLocales: const [Locale('ko')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: container.read(routerProvider),
      ),
    ),
  );
  await tester.tap(find.bySemanticsLabel('추가'));
  await tester.pumpAndSettle();
  return container;
}

Finder get saveButton => find.bySemanticsLabel('루틴 저장');

bool saveEnabled(WidgetTester tester) =>
    tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed != null;

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).first);
  await tester.pumpAndSettle();
}

Future<void> fillNameAndSpace(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).first, '창틀 청소');
  await tapText(tester, '선택해 주세요');
  await tapText(tester, '욕실');
}

void main() {
  testWidgets('이름과 공간이 있어야 저장할 수 있다', (tester) async {
    await pumpCreate(tester);
    expect(saveEnabled(tester), isFalse);

    await tester.enterText(find.byType(TextField).first, '  ');
    await tester.pump();
    expect(saveEnabled(tester), isFalse);

    await tester.enterText(find.byType(TextField).first, '창틀 청소');
    await tester.pump();
    expect(saveEnabled(tester), isFalse); // 공간 없음

    await tapText(tester, '선택해 주세요');
    await tapText(tester, '욕실');
    expect(saveEnabled(tester), isTrue);
  });

  testWidgets('저장하면 홈 목록에 들어가고 스낵바가 뜬다', (tester) async {
    final container = await pumpCreate(tester);
    await fillNameAndSpace(tester);

    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('루틴을 추가했어요'), findsOneWidget);
    final added = container
        .read(homeTasksProvider)
        .where((t) => t.routine.title == '창틀 청소')
        .single;
    expect(added.routine.space, '욕실');
    expect(added.scheduledDate, today); // 시작일 기본 오늘
    expect(added.routine.ruleInterval, 1);
  });

  testWidgets('주기를 바꾸면 다음 예정일 미리보기가 바뀐다', (tester) async {
    await pumpCreate(tester);
    expect(find.text('다음 예정일: 12월 14일, 12월 21일, 12월 28일'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('늘리기'));
    await tester.pump();
    expect(find.text('2주마다'), findsOneWidget);
    expect(find.text('다음 예정일: 12월 14일, 12월 28일, 1월 11일'), findsOneWidget);
  });

  testWidgets('템플릿 칩은 필드를 채우고, 필드를 고치면 선택이 풀린다', (tester) async {
    await pumpCreate(tester);
    Color? chipColor() {
      final chip = find.descendant(
        of: find.widgetWithText(AppFilterChip, '정수기 필터 6개월'),
        matching: find.byType(Container),
      );
      return (tester.widget<Container>(chip.first).decoration as BoxDecoration)
          .color;
    }

    await tapText(tester, '정수기 필터 6개월');
    expect(find.text('정수기 필터 교체'), findsOneWidget);
    expect(find.text('6개월마다'), findsOneWidget);
    expect(find.text('주방'), findsOneWidget);
    expect(find.text('구매 링크 (선택)'), findsOneWidget); // 소모품
    expect(chipColor(), AppColors.primary);
    expect(saveEnabled(tester), isTrue);

    await tester.tap(find.bySemanticsLabel('줄이기'));
    await tester.pump();
    expect(chipColor(), isNot(AppColors.primary));
  });

  testWidgets('구매 링크는 http(s)만 받고, 소모품이 아니면 저장하지 않는다', (tester) async {
    final container = await pumpCreate(tester);
    await tapText(tester, '정수기 필터 6개월');
    final url = find.widgetWithText(TextField, '구매 링크 (선택)');

    await tester.enterText(url, 'www.coupang.com');
    await tester.pump();
    expect(find.text('링크 주소를 확인해 주세요'), findsOneWidget);
    expect(saveEnabled(tester), isFalse);

    await tester.enterText(url, 'https://www.coupang.com/x');
    await tester.pump();
    expect(find.text('링크 주소를 확인해 주세요'), findsNothing);
    expect(saveEnabled(tester), isTrue);

    // 카테고리를 청소로 바꾸면 링크 칸이 사라지고 저장 때 버려진다.
    await tester.tap(find.text('청소').first);
    await tester.pump();
    expect(find.text('구매 링크 (선택)'), findsNothing);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    final saved = container
        .read(homeTasksProvider)
        .firstWhere((t) => t.routine.title == '정수기 필터 교체');
    expect(saved.routine.purchaseUrl, isNull);
  });

  testWidgets('단위를 바꾸면 주기가 새 단위의 최대값으로 줄어든다', (tester) async {
    await pumpCreate(tester);
    await tester.tap(find.text('일'));
    await tester.pump();
    for (var i = 1; i < 60; i++) {
      await tester.tap(find.bySemanticsLabel('늘리기'));
      await tester.pump();
    }
    expect(find.text('60일마다'), findsOneWidget);

    await tester.tap(find.text('주'));
    await tester.pump();
    expect(find.text('52주마다'), findsOneWidget);
  });

  testWidgets('알림을 끄면 시간과 미리 알림이 숨는다', (tester) async {
    await pumpCreate(tester);
    expect(find.text('오전 9:00'), findsOneWidget);
    expect(find.text('1일 전'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(find.text('오전 9:00'), findsNothing);
    expect(find.text('1일 전'), findsNothing);
  });

  testWidgets('안 바꿨으면 그냥 닫히고, 바꿨으면 버릴지 묻는다', (tester) async {
    await pumpCreate(tester);
    await tester.tap(find.byTooltip('뒤로'));
    await tester.pumpAndSettle();
    expect(find.text('루틴 추가'), findsNothing); // 홈으로 돌아옴

    await tester.tap(find.bySemanticsLabel('추가'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '창틀');
    await tester.pump();
    await tester.tap(find.byTooltip('뒤로'));
    await tester.pumpAndSettle();
    expect(find.text('작성 중인 내용을 버릴까요?'), findsOneWidget);

    await tapText(tester, '계속 쓰기');
    expect(find.text('루틴 추가'), findsOneWidget);

    await tester.tap(find.byTooltip('뒤로'));
    await tester.pumpAndSettle();
    await tapText(tester, '버리기');
    expect(find.text('루틴 추가'), findsNothing);
  });
}
