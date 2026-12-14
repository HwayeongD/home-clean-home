import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homecleanhome/theme/app_theme.dart';
import 'package:homecleanhome/widgets/screen_scaffold.dart';

void main() {
  for (final where in ['header', 'body']) {
    testWidgets('키보드가 올라와 낮은 화면 배치로 바뀌어도 $where 입력창의 포커스가 유지된다', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: ScreenScaffold(
            header: const TextField(key: ValueKey('header')),
            // 실제 화면처럼 본문은 스크롤 목록.
            body: ListView(children: const [TextField(key: ValueKey('body'))]),
          ),
        ),
      );
      final field = find.byKey(ValueKey(where));
      await tester.enterText(field, '욕실');

      tester.view.viewInsets = const FakeViewPadding(bottom: 420);
      await tester.pumpAndSettle();

      // 낮은 화면 배치: 위 영역이 스크롤 구조 안으로 들어간다.
      expect(
        find.ancestor(
          // 본문에 포커스가 가면 위 영역은 화면 밖으로 올라가므로 밖까지 찾는다.
          of: find.byKey(const ValueKey('header'), skipOffstage: false),
          matching: find.byType(NestedScrollView),
        ),
        findsOneWidget,
      );
      final editable = tester.widget<EditableText>(
        find.descendant(of: field, matching: find.byType(EditableText)),
      );
      expect(editable.focusNode.hasFocus, isTrue);
      expect(editable.controller.text, '욕실');
      expect(tester.testTextInput.isVisible, isTrue);
      expect(tester.takeException(), isNull);
    });
  }
}
