import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';

/// surfaceMuted 트랙 안에 흰 알약. 선택 글자는 primary 굵게.
class SegmentedControl extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSpacing.minTouch,
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == selectedIndex,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(i),
                  child: Container(
                    margin: const EdgeInsets.all(AppSpacing.xs),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color:
                          i == selectedIndex
                              ? AppColors.surface
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                    ),
                    child: Text(
                      labels[i],
                      style: AppTypography.label
                          .copyWith(
                            color:
                                i == selectedIndex
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                          )
                          .weight(
                            i == selectedIndex
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
