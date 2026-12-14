import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';

/// 보조 버튼: lavenderBorder 테두리 + primary 글자.
class OutlinePillButton extends StatelessWidget {
  const OutlinePillButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        // 터치 영역 44, 보이는 높이는 32
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
          child: Center(
            widthFactor: 1,
            child: Container(
              height: AppSpacing.outlineButtonHeight,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                border: Border.all(color: AppColors.lavenderBorder),
              ),
              child: Text(
                label,
                style: AppTypography.caption
                    .copyWith(color: AppColors.primary)
                    .weight(FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
