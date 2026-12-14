import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';

/// 진행 바 + "5개 중 2개 완료" / "12일 연속 달성 중".
class ProgressSummary extends StatelessWidget {
  const ProgressSummary({
    super.key,
    required this.done,
    required this.total,
    this.streakDays,
  });

  final int done;
  final int total;
  final int? streakDays;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : done / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: AppSpacing.progressBar,
            color: AppColors.primary,
            backgroundColor: AppColors.lavenderTrack,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$total개 중 $done개 완료', style: AppTypography.caption),
            if (streakDays case final d?)
              Text(
                '$d일 연속 달성 중',
                style: AppTypography.caption
                    .copyWith(color: AppColors.lavenderText)
                    .weight(FontWeight.w700),
              ),
          ],
        ),
      ],
    );
  }
}
