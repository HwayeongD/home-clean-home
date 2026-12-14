import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:homecleanhome/app.dart';

Future<void> pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: App()));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('앱이 홈 탭에서 시작하고 하단 탭 5개를 보여준다', (tester) async {
    await pumpApp(tester);

    expect(find.byType(NavigationBar), findsOneWidget);
    for (final label in ['홈', '루틴', '꿀템', '커뮤니티', '마이']) {
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }
    expect(find.widgetWithText(AppBar, '홈'), findsOneWidget);
  });

  testWidgets('탭을 누르면 해당 화면으로 바뀐다', (tester) async {
    await pumpApp(tester);

    for (final tab in ['루틴', '꿀템', '커뮤니티', '마이']) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, tab), findsOneWidget);
    }
  });

  testWidgets('꿀템·커뮤니티 탭은 준비 중 화면이다', (tester) async {
    await pumpApp(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('꿀템'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('준비 중이에요'), findsOneWidget);
  });
}
