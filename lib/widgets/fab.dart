import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';

/// 56 원형 primary + 아이콘. [label] 을 주면 "글쓰기" 같은 확장형.
class Fab extends StatelessWidget {
  const Fab({
    super.key,
    required this.onPressed,
    this.icon = Icons.add,
    this.label,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label ?? '추가',
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          height: AppSpacing.fab,
          constraints: const BoxConstraints(minWidth: AppSpacing.fab),
          padding: EdgeInsets.symmetric(
            horizontal: label == null ? 0 : AppSpacing.xl,
          ),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            boxShadow: const [
              BoxShadow(
                color: AppColors.fabShadow,
                blurRadius: AppSpacing.fabShadowBlur,
                offset: Offset(0, AppSpacing.fabShadowOffsetY),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.onPrimary, size: AppSpacing.iconSize),
              if (label case final l?) ...[
                const SizedBox(width: AppSpacing.sm),
                // 읽기 라벨은 바깥 Semantics 에 있어서 중복해서 읽지 않게 뺀다.
                ExcludeSemantics(
                  child: Text(
                    l,
                    style: AppTypography.section.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
