import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';

/// 목록에서 하나 고르는 시트. 고른 항목, 그냥 닫으면 null.
Future<String?> showOptionSheet(
  BuildContext context, {
  required String title,
  required List<String> options,
  String? selected,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // 스크롤한 행이 둥근 모서리 밖으로 나오지 않게.
    clipBehavior: Clip.antiAlias,
    builder:
        (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  AppSpacing.xl,
                  AppSpacing.screenPadding,
                  AppSpacing.sm,
                ),
                child: Text(title, style: AppTypography.title),
              ),
              // 항목이 많으면 시트 안에서 스크롤.
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    for (final option in options)
                      _OptionRow(
                        label: option,
                        isSelected: option == selected,
                        onTap: () => Navigator.pop(context, option),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
  );
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: AppSpacing.rowPaddingV,
          ),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.surfaceMuted)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style:
                      isSelected
                          ? AppTypography.body
                              .copyWith(color: AppColors.primary)
                              .weight(FontWeight.w700)
                          : AppTypography.body,
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check,
                  size: AppSpacing.iconSize,
                  color: AppColors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
