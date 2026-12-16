import 'dart:math';

import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';

/// 완료 모션(docs/04): 눌림 → 채움 + 거품 6개 → 사라짐.
/// [done]이 false→true 로 바뀔 때만 재생한다. '동작 줄이기'면 바로 완료 모습.
class CompletionBurst extends StatefulWidget {
  const CompletionBurst({super.key, required this.done, required this.builder});

  /// 총 길이. 취소선(RoutineRow)도 이 시간 뒤에 긋는다.
  static const duration = Duration(milliseconds: 480);

  final bool done;

  /// [filled]가 true면 완료 모습, false면 완료 전 테두리 원을 돌려준다.
  final Widget Function(bool filled) builder;

  @override
  State<CompletionBurst> createState() => _CompletionBurstState();
}

class _CompletionBurstState extends State<CompletionBurst>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: CompletionBurst.duration,
    value: 1,
  );

  // 채우기 전 눌리는 동안은 완료 직전의 원(밀린 일이면 빨간 테두리)을 그린다.
  late Widget Function(bool filled) _before;

  @override
  void didUpdateWidget(CompletionBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.done == oldWidget.done) return;
    if (widget.done && !MediaQuery.disableAnimationsOf(context)) {
      _before = oldWidget.builder;
      _controller.forward(from: 0);
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final ms = _controller.value * CompletionBurst.duration.inMilliseconds;
        final playing = widget.done && _controller.value < 1;
        // 0~100ms 눌림(0.88배), 220ms에 채운 뒤 300ms까지 원래 크기로.
        final scale = !playing
            ? 1.0
            : ms < 220
            ? 1 - 0.12 * min(ms / 100, 1)
            : min(0.88 + 0.12 * (ms - 220) / 80, 1.0);
        return CustomPaint(
          painter: playing && ms >= 220
              ? BubblePainter((ms - 220) / 260)
              : null,
          child: Transform.scale(
            scale: scale,
            child: playing && ms < 220
                ? _before(false)
                : widget.builder(widget.done),
          ),
        );
      },
    );
  }
}

/// 거품 6개. [progress] 0→1 동안 반지름 30까지 퍼지고 후반에 흐려진다.
@visibleForTesting
class BubblePainter extends CustomPainter {
  const BubblePainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final distance = 13 + 17 * Curves.easeOut.transform(progress);
    final opacity = min(2 * (1 - progress), 1.0);
    for (var i = 0; i < 6; i++) {
      // 위아래 행에 덜 가리도록 정수직(90°) 방향은 비운다.
      final angle = i * pi / 3;
      final color = i.isEven ? AppColors.lavender : AppColors.lavenderMid;
      canvas.drawCircle(
        size.center(Offset.zero) + Offset(cos(angle), sin(angle)) * distance,
        const [5.5, 3.5, 4.5][i % 3], // 지름 11·7·9
        Paint()..color = color.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(BubblePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
