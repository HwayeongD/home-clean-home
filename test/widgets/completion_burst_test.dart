import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_theme.dart';
import 'package:homecleanhome/widgets/check_circle.dart';
import 'package:homecleanhome/widgets/completion_burst.dart';
import 'package:homecleanhome/widgets/routine_row.dart';

/// 홈처럼 완료하면 밀기가 꺼지는 행.
class _Row extends StatefulWidget {
  const _Row({this.done = false});

  final bool done;

  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> {
  late var done = widget.done;

  @override
  Widget build(BuildContext context) => RoutineRow(
    key: const ValueKey('r'),
    title: '청소',
    state: done ? CheckState.done : CheckState.todo,
    onCheck: () => setState(() => done = !done),
    onSkip: done ? null : () {},
  );
}

Widget _app({bool done = false, bool reduceMotion = false}) => MaterialApp(
  theme: AppTheme.light,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: child!,
  ),
  home: Scaffold(body: _Row(done: done)),
);

final _bubbles = find.byWidgetPredicate(
  (w) => w is CustomPaint && w.painter is BubblePainter,
);
final _check = find.byIcon(Icons.check);

TextDecoration? _decoration(WidgetTester tester) =>
    tester.widget<Text>(find.text('청소')).style!.decoration;

void main() {
  testWidgets('완료하면 채움 → 거품 → 취소선 순서로 0.5초 안에 끝난다', (tester) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }
        return null;
      },
    );
    await tester.pumpWidget(_app());
    await tester.tap(find.byType(CheckCircle));
    await tester.pump();
    expect(haptics, ['HapticFeedbackType.lightImpact']);

    await tester.pump(const Duration(milliseconds: 100));
    expect(_check, findsNothing);
    expect(_bubbles, findsNothing);

    await tester.pump(const Duration(milliseconds: 200));
    expect(_check, findsOneWidget);
    expect(_bubbles, findsOneWidget);
    expect(_decoration(tester), isNull);

    await tester.pump(const Duration(milliseconds: 200));
    expect(_bubbles, findsNothing);
    expect(_decoration(tester), TextDecoration.lineThrough);

    // 취소는 바로 돌아가고 진동도 없다.
    await tester.tap(find.byType(CheckCircle));
    await tester.pump();
    expect(_check, findsNothing);
    expect(_bubbles, findsNothing);
    expect(_decoration(tester), isNull);
    expect(haptics, hasLength(1));
  });

  testWidgets('밀린 일은 채워지기 전까지 빨간 테두리를 유지한다', (tester) async {
    Widget circle(CheckState state) => MaterialApp(
      theme: AppTheme.light,
      home: CheckCircle(state: state),
    );
    await tester.pumpWidget(circle(CheckState.overdue));
    await tester.pumpWidget(circle(CheckState.done));
    await tester.pump(const Duration(milliseconds: 100));

    final box = tester.widget<Container>(
      find.descendant(
        of: find.byType(CheckCircle),
        matching: find.byType(Container),
      ),
    );
    final border = (box.decoration! as BoxDecoration).border! as Border;
    expect(border.top.color, AppColors.danger);
  });

  testWidgets('처음부터 완료인 행은 재생하지 않는다', (tester) async {
    await tester.pumpWidget(_app(done: true));
    expect(_check, findsOneWidget);
    expect(_decoration(tester), TextDecoration.lineThrough);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('동작 줄이기면 거품 없이 바로 완료', (tester) async {
    await tester.pumpWidget(_app(reduceMotion: true));
    await tester.tap(find.byType(CheckCircle));
    await tester.pump();
    expect(_check, findsOneWidget);
    expect(_bubbles, findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    expect(_decoration(tester), TextDecoration.lineThrough);
  });
}
