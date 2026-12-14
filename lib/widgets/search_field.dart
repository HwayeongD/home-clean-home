import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';

/// 44 높이 알약형 검색창.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    this.controller,
    this.hint = '검색',
    this.onChanged,
  });

  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.searchHeight,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: AppTypography.body,
        decoration: InputDecoration(
          hintText: hint,
          isDense: true,
          fillColor: AppColors.surfaceMuted,
          prefixIcon: const Icon(
            Icons.search,
            size: AppSpacing.iconSize,
            color: AppColors.textSecondary,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          border: _noBorder,
          enabledBorder: _noBorder,
          focusedBorder: _noBorder,
        ),
      ),
    );
  }

  static final _noBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
    borderSide: BorderSide.none,
  );
}
