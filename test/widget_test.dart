import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homecleanhome/app.dart';
import 'package:homecleanhome/router.dart';
import 'package:homecleanhome/widgets/app_tab_bar.dart';

void main() {
  testWidgets('하단 탭 5개가 보이고 꿀템은 준비 중이다', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [startLocationProvider.overrideWithValue('/home')],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();

    for (final label in ['홈', '루틴', '꿀템', '커뮤니티', '마이']) {
      expect(find.text(label), findsWidgets);
    }

    await tester.tap(
      find.descendant(of: find.byType(AppTabBar), matching: find.text('꿀템')),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('준비 중'), findsOneWidget);
  });
}
