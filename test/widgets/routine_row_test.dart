import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homecleanhome/theme/app_theme.dart';
import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/widgets/check_circle.dart';
import 'package:homecleanhome/widgets/primary_button.dart';
import 'package:homecleanhome/widgets/progress_summary.dart';
import 'package:homecleanhome/widgets/routine_row.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('RoutineRow: 오른쪽으로 밀면 건너뛰기, 왼쪽으로 밀면 미루기', (tester) async {
    var skipped = 0;
    var postponed = 0;
    await tester.pumpWidget(
      _wrap(
        RoutineRow(
          key: const ValueKey('bath'),
          title: '욕실 청소',
          onSkip: () => skipped++,
          onPostpone: () => postponed++,
        ),
      ),
    );

    await tester.drag(find.text('욕실 청소'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect((skipped, postponed), (1, 0));

    await tester.drag(find.text('욕실 청소'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect((skipped, postponed), (1, 1));
  });

  testWidgets('RoutineRow: 같은 제목이어도 key가 다르면 목록에 함께 둘 수 있다', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Column(
          children: [
            RoutineRow(key: const ValueKey(1), title: '청소', onSkip: () {}),
            RoutineRow(key: const ValueKey(2), title: '청소', onSkip: () {}),
          ],
        ),
      ),
    );
    expect(find.text('청소'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProgressSummary: total이 0이어도 에러 없이 0% 표시', (tester) async {
    await tester.pumpWidget(_wrap(const ProgressSummary(done: 0, total: 0)));

    expect(find.text('0개 중 0개 완료'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 0.0);
  });

  testWidgets('ProgressSummary: 5개 중 2개는 0.4', (tester) async {
    await tester.pumpWidget(_wrap(const ProgressSummary(done: 2, total: 5)));

    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 0.4);
  });

  testWidgets('RoutineRow: 스와이프를 쓰는데 key가 없으면 assert로 알려준다', (tester) async {
    await tester.pumpWidget(_wrap(RoutineRow(title: '청소', onSkip: () {})));
    expect(tester.takeException(), isAssertionError);
  });

  Color? buttonColor(WidgetTester tester) {
    final box = tester.widget<Container>(
      find.descendant(
        of: find.byType(PrimaryButton),
        matching: find.byType(Container),
      ),
    );
    return (box.decoration as BoxDecoration).color;
  }

  testWidgets('PrimaryButton: 누르면 primaryPressed, 떼면 primary로 돌아온다', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(PrimaryButton(label: '저장', onPressed: () {})),
    );
    expect(buttonColor(tester), AppColors.primary);

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('저장')),
    );
    await tester.pump();
    expect(buttonColor(tester), AppColors.primaryPressed);

    await gesture.up();
    await tester.pump();
    expect(buttonColor(tester), AppColors.primary);
  });

  testWidgets('PrimaryButton: 누른 채 밖으로 끌면 취소되고, 비활성은 색이 안 변한다', (tester) async {
    await tester.pumpWidget(
      _wrap(PrimaryButton(label: '저장', onPressed: () {})),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('저장')),
    );
    await tester.pump();
    await gesture.moveBy(const Offset(0, 300));
    await gesture.up();
    await tester.pump();
    expect(buttonColor(tester), AppColors.primary);

    await tester.pumpWidget(_wrap(const PrimaryButton(label: '저장')));
    final g2 = await tester.startGesture(tester.getCenter(find.text('저장')));
    await tester.pump();
    expect(buttonColor(tester), AppColors.outline);
    await g2.up();
  });

  testWidgets('RoutineRow: 체크 원이 제목을 읽기 라벨로 가진다', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap(const RoutineRow(title: '욕실 청소')));

    expect(tester.getSemantics(find.byType(CheckCircle)).label, '욕실 청소');
    handle.dispose();
  });
}
