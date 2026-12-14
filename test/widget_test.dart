import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homecleanhome/app.dart';

void main() {
  testWidgets('하단 탭 5개가 보이고 꿀템은 준비 중이다', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pumpAndSettle();

    for (final label in ['홈', '루틴', '꿀템', '커뮤니티', '마이']) {
      expect(find.text(label), findsWidgets);
    }

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('꿀템'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('준비 중'), findsOneWidget);
  });
}
