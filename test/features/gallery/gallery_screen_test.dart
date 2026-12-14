import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homecleanhome/features/gallery/gallery_screen.dart';
import 'package:homecleanhome/theme/app_theme.dart';

void main() {
  testWidgets('갤러리가 에러 없이 뜨고 주요 컴포넌트 문구가 보인다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const GalleryScreen()),
    );

    expect(find.text('컴포넌트 갤러리'), findsOneWidget);
    expect(find.text('할 때 됐어요'), findsOneWidget);
    expect(find.text('5개 중 2개 완료'), findsOneWidget);
    expect(find.text('커뮤니티'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
