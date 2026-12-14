import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';

/// 주 버튼. [onPressed] 가 null 이면 비활성.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          height: AppSpacing.primaryButtonHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: enabled ? AppColors.primary : AppColors.outline,
            borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          ),
          child: Text(
            label,
            style: AppTypography.title.copyWith(color: AppColors.onPrimary),
          ),
        ),
      ),
    );
  }
}
