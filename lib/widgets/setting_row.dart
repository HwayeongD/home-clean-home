import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';

/// 왼쪽 라벨, 오른쪽 값(primary) + ›.
class SettingRow extends StatelessWidget {
  const SettingRow({super.key, required this.label, this.value, this.onTap});

  final String label;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenPadding,
          vertical: AppSpacing.rowPaddingV,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(bottom: BorderSide(color: AppColors.surfaceMuted)),
        ),
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppTypography.body)),
            if (value case final v?)
              Text(
                v,
                style: AppTypography.body.copyWith(color: AppColors.primary),
              ),
            const Icon(
              Icons.chevron_right,
              size: AppSpacing.iconSize,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
