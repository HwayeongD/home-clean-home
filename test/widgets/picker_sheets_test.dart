import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homecleanhome/theme/app_theme.dart';
import 'package:homecleanhome/widgets/option_sheet.dart';
import 'package:homecleanhome/widgets/wheel_sheet.dart';

/// 버튼을 눌러 시트를 열고, 돌려받은 값을 [results] 에 모은다.
Future<List<T?>> _open<T>(
  WidgetTester tester,
  Future<T?> Function(BuildContext context) show,
) async {
  final results = <T?>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      supportedLocales: const [Locale('ko')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Builder(
        builder:
            (context) => TextButton(
              onPressed: () async => results.add(await show(context)),
              child: const Text('열기'),
            ),
      ),
    ),
  );
  await tester.tap(find.text('열기'));
  await tester.pumpAndSettle();
  return results;
}

Future<void> _tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

CupertinoDatePicker _wheel(WidgetTester tester) =>
    tester.widget(find.byType(CupertinoDatePicker));

void main() {
  Future<DateTime?> showDate(BuildContext context, DateTime initial) =>
      showDateWheelSheet(
        context,
        initial: initial,
        min: DateTime(2026, 12, 14, 15),
        max: DateTime(2027, 12, 14),
      );

  testWidgets('날짜 휠: 한국어로 보이고, 돌린 뒤 완료하면 그 날짜를 돌려준다', (tester) async {
    final results = await _open<DateTime>(
      tester,
      (c) => showDate(c, DateTime(2026, 12, 14)),
    );
    expect(find.text('12월'), findsWidgets);

    await tester.drag(find.text('14일'), const Offset(0, -32));
    await tester.pumpAndSettle();
    await _tapAndSettle(tester, find.text('완료'));

    expect(results, [DateTime(2026, 12, 15)]);
  });

  testWidgets('날짜 휠: 범위 밖 초기값은 최소·최대 날짜로 맞춘다', (tester) async {
    for (final (initial, expected) in [
      (DateTime(2026, 1, 1), DateTime(2026, 12, 14)),
      (DateTime(2030, 1, 1), DateTime(2027, 12, 14)),
    ]) {
      final results = await _open<DateTime>(
        tester,
        (c) => showDate(c, initial),
      );
      await _tapAndSettle(tester, find.text('완료'));
      expect(results, [expected]);
    }
  });

  testWidgets('시간 휠: 10분 단위이고, 어긋난 분은 내림해서 연다', (tester) async {
    final results = await _open<TimeOfDay>(
      tester,
      (c) =>
          showTimeWheelSheet(c, initial: const TimeOfDay(hour: 9, minute: 7)),
    );
    expect(_wheel(tester).minuteInterval, 10);
    expect(find.text('오전'), findsOneWidget);
    await _tapAndSettle(tester, find.text('완료'));

    expect(results, [const TimeOfDay(hour: 9, minute: 0)]);
  });

  testWidgets('휠: 완료 없이 바깥을 눌러 닫으면 null', (tester) async {
    final results = await _open<TimeOfDay>(
      tester,
      (c) =>
          showTimeWheelSheet(c, initial: const TimeOfDay(hour: 9, minute: 0)),
    );
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(results, [null]);
  });

  testWidgets('목록 시트: 현재 선택을 표시하고, 누른 항목을 돌려준다', (tester) async {
    final results = await _open<String>(
      tester,
      (c) => showOptionSheet(
        c,
        title: '공간',
        options: ['거실', '주방'],
        selected: '거실',
      ),
    );
    expect(find.byIcon(Icons.check), findsOneWidget);
    // 화면 낭독기에도 "선택됨"으로 알려야 한다.
    bool? isSelected(String label) =>
        tester
            .widget<Semantics>(
              find
                  .ancestor(
                    of: find.text(label),
                    matching: find.byType(Semantics),
                  )
                  .first,
            )
            .properties
            .selected;
    expect((isSelected('거실'), isSelected('주방')), (true, false));

    await _tapAndSettle(tester, find.text('주방'));
    expect(results, ['주방']);
  });

  testWidgets('가로 화면에서도 두 시트가 넘치지 않고, 긴 목록은 스크롤된다', (tester) async {
    tester.view.physicalSize = const Size(667, 320);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _open<TimeOfDay>(
      tester,
      (c) =>
          showTimeWheelSheet(c, initial: const TimeOfDay(hour: 9, minute: 0)),
    );
    expect(tester.takeException(), isNull);
    await _tapAndSettle(tester, find.text('완료'));

    final results = await _open<String>(
      tester,
      (c) => showOptionSheet(
        c,
        title: '공간',
        options: [for (var i = 1; i <= 20; i++) '방 $i'],
      ),
    );
    await tester.scrollUntilVisible(
      find.text('방 20'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await _tapAndSettle(tester, find.text('방 20'));
    expect(results, ['방 20']);
    expect(tester.takeException(), isNull);
  });
}
