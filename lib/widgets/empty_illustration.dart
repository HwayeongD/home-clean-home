import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';

enum IllustrationKind { allDone, noRoutine }

/// 빈 화면·모두 완료 일러스트 + 안내 문구(docs/04). 그림은 라벤더 단계만 쓴다.
class EmptyIllustration extends StatelessWidget {
  const EmptyIllustration(
    this.kind, {
    super.key,
    this.title,
    required this.message,
  });

  const EmptyIllustration.noRoutine({super.key})
    : kind = IllustrationKind.noRoutine,
      title = '집에 맞는 루틴부터 채워 볼까요?',
      message = '+ 버튼으로 루틴을 추가해 보세요.';

  final IllustrationKind kind;
  final String? title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final allDone = kind == IllustrationKind.allDone;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: CustomPaint(
              size: allDone ? const Size(240, 140) : const Size(200, 160),
              painter: allDone
                  ? const _AllDonePainter()
                  : const _SprayPainter(),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (title case final t?) ...[
            Text(t, textAlign: TextAlign.center, style: AppTypography.section),
            const SizedBox(height: AppSpacing.sm),
          ],
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.bodyRegular,
          ),
        ],
      ),
    );
  }
}

/// 루틴이 하나도 없을 때의 시트 본문(홈·루틴 목록).
const noRoutineBody = Center(
  child: SingleChildScrollView(
    // 마지막 문구가 추가 버튼에 가리지 않게.
    padding: EdgeInsets.only(bottom: AppSpacing.fab),
    child: EmptyIllustration.noRoutine(),
  ),
);

Paint _fill(Color color) => Paint()..color = color;

Paint _line(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

void _bubbles(Canvas canvas, List<(double, double, double, Color)> list) {
  for (final (x, y, r, color) in list) {
    canvas.drawCircle(Offset(x, y), r, _fill(color));
  }
}

// 좌표는 디자인 아트보드의 SVG 그대로.
class _AllDonePainter extends CustomPainter {
  const _AllDonePainter();

  @override
  void paint(Canvas canvas, Size size) {
    _bubbles(canvas, const [
      (178, 38, 14, AppColors.lavenderMid),
      (198, 76, 7, AppColors.lavender),
      (64, 44, 10, AppColors.lavenderMid),
      (48, 90, 6, AppColors.lavender),
      (170, 114, 5, AppColors.lavenderBorder),
      (82, 120, 4, AppColors.lavenderMid),
    ]);
    const center = Offset(120, 72);
    canvas.drawCircle(center, 46, _fill(AppColors.lavenderSoft));
    canvas.drawCircle(center, 46, _line(AppColors.lavenderMid, 2));
    canvas.drawPath(
      Path()
        ..moveTo(94, 54)
        ..arcToPoint(const Offset(112, 40), radius: const Radius.circular(30)),
      _line(AppColors.surface, 5),
    );
    canvas.drawPath(
      Path()
        ..moveTo(101, 73)
        ..lineTo(114, 86)
        ..lineTo(140, 59),
      _line(AppColors.lavender, 7),
    );
  }

  @override
  bool shouldRepaint(_AllDonePainter oldDelegate) => false;
}

class _SprayPainter extends CustomPainter {
  const _SprayPainter();

  @override
  void paint(Canvas canvas, Size size) {
    _bubbles(canvas, const [
      (54, 96, 10, AppColors.lavenderMid),
      (40, 124, 5, AppColors.lavender),
      (160, 34, 9, AppColors.lavenderMid),
      (178, 18, 5, AppColors.lavender),
      (176, 48, 4, AppColors.lavenderBorder),
    ]);
    final outline = _line(AppColors.lavenderText, 4);
    void shape(Path path, Color color) {
      canvas.drawPath(path, _fill(color));
      canvas.drawPath(path, outline);
    }

    shape(
      Path()..addRRect(
        RRect.fromLTRBR(80, 64, 134, 148, const Radius.circular(14)),
      ),
      AppColors.lavenderSoft,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(90, 96, 124, 120, const Radius.circular(5)),
      _fill(AppColors.lavenderMid),
    );
    shape(
      Path()..addRect(const Rect.fromLTWH(94, 48, 26, 16)),
      AppColors.surface,
    );
    shape(
      Path()
        ..moveTo(86, 48)
        ..lineTo(86, 34)
        ..arcToPoint(const Offset(90, 30), radius: const Radius.circular(4))
        ..lineTo(136, 30)
        ..lineTo(144, 38)
        ..lineTo(120, 38)
        ..lineTo(120, 48)
        ..close(),
      AppColors.surface,
    );
    canvas.drawPath(
      Path()
        ..moveTo(96, 48)
        ..quadraticBezierTo(86, 58, 92, 70),
      outline,
    );
  }

  @override
  bool shouldRepaint(_SprayPainter oldDelegate) => false;
}
