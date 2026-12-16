import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';

/// "D-3" 같은 작은 원형 배지. 글자가 길어지면 알약 모양으로 늘어난다.
class DdayBadge extends StatelessWidget {
  const DdayBadge(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minWidth: AppSpacing.ddayBadge,
        minHeight: AppSpacing.ddayBadge,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.ddayPaddingH),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.lavenderSoft,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Text(
        text,
        style: AppTypography.micro
            .copyWith(color: AppColors.lavenderText)
            .weight(FontWeight.w700),
      ),
    );
  }
}
