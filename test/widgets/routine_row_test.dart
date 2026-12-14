import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homecleanhome/theme/app_theme.dart';
import 'package:homecleanhome/widgets/progress_summary.dart';
import 'package:homecleanhome/widgets/routine_row.dart';

Widget _wrap(Widget child) =>
    MaterialApp(theme: AppTheme.light, home: Scaffold(body: child));

void main() {
  testWidgets('RoutineRow: 오른쪽으로 밀면 건너뛰기, 왼쪽으로 밀면 미루기', (tester) async {
    var skipped = 0;
    var postponed = 0;
    await tester.pumpWidget(
      _wrap(
        RoutineRow(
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
}
