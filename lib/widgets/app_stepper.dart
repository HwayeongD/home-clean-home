import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';

/// 32 원형 −/+ 버튼과 가운데 값 ("2주마다"). 값의 범위 검사는 쓰는 쪽 몫.
/// 버튼 콜백이 null 이면 그 버튼은 비활성(흐리게).
class AppStepper extends StatelessWidget {
  const AppStepper({super.key, required this.value, this.onMinus, this.onPlus});

  final String value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepButton(icon: Icons.remove, label: '줄이기', onTap: onMinus),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Text(value, style: AppTypography.body),
        ),
        _StepButton(icon: Icons.add, label: '늘리기', onTap: onPlus),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      enabled: onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: AppSpacing.minTouch,
          height: AppSpacing.minTouch,
          child: Center(
            child: Container(
              width: AppSpacing.stepperButton,
              height: AppSpacing.stepperButton,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.outline),
              ),
              child: Icon(
                icon,
                size: AppSpacing.iconSmall,
                color:
                    onTap == null
                        ? AppColors.textTertiary
                        : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
