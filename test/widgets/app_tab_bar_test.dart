import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homecleanhome/theme/app_theme.dart';
import 'package:homecleanhome/widgets/app_tab_bar.dart';

void main() {
  testWidgets('AppTabBar: 글자 크기 200%에서도 넘치지 않는다', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder:
            (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
        home: Scaffold(
          bottomNavigationBar: AppTabBar(
            selectedIndex: 0,
            onSelected: (_) {},
            items: const [
              AppTabItem(label: '홈', icon: Icons.home_outlined),
              AppTabItem(label: '루틴', icon: Icons.checklist),
              AppTabItem(label: '꿀템', icon: Icons.lightbulb_outline),
              AppTabItem(label: '커뮤니티', icon: Icons.forum_outlined),
              AppTabItem(label: '마이', icon: Icons.person_outline),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    // 탭 글자는 1.5배까지만 커져서 "커뮤니티"가 한 줄로 남는다.
    final label = tester.getSize(find.text('커뮤니티'));
    expect(label.width, greaterThan(label.height * 2));
  });
}
