import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homecleanhome/theme/app_theme.dart';
import 'package:homecleanhome/widgets/store_buttons.dart';

void main() {
  testWidgets('StoreButtons: 제휴 고지가 판매처 버튼 위에 있고 확정 표현이다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: StoreButtons()),
      ),
    );

    final notice = find.textContaining('제휴 링크예요');
    expect(notice, findsOneWidget);
    expect(find.textContaining('제공받아요'), findsOneWidget);
    expect(find.textContaining('받을 수'), findsNothing);
    expect(
      tester.getTopLeft(notice).dy,
      lessThan(tester.getTopLeft(find.text('쿠팡')).dy),
    );
  });
}
