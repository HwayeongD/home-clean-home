import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';

/// 필터 칩. Material 의 FilterChip 과 이름이 겹치지 않게 App 접두사를 붙였다.
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.selectedColor = AppColors.textPrimary,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color selectedColor; // 선택된 칩 배경. S05 템플릿 칩은 primary

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // 눈에 보이는 칩은 chipHeight, 터치 영역은 최소 44. 글자가 커지면 함께 커진다.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Container(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.chipHeight,
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              decoration: BoxDecoration(
                color: selected ? selectedColor : AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  label,
                  style: AppTypography.label.copyWith(
                    color: selected
                        ? AppColors.onPrimary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 칩들을 가로 스크롤로 나열한다.
class AppFilterChipRow extends StatelessWidget {
  const AppFilterChipRow({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.selectedColor = AppColors.textPrimary,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Color selectedColor;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            AppFilterChip(
              label: labels[i],
              selected: i == selectedIndex,
              onTap: () => onSelected(i),
              selectedColor: selectedColor,
            ),
          ],
        ],
      ),
    );
  }
}
