import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';

enum Store {
  coupang('쿠팡'),
  naver('네이버'),
  ohouse('오늘의집');

  const Store(this.label);
  final String label;
}

/// 판매처 3열 버튼 + 제휴 고지 문구. 소모품 루틴 상세에서만 쓴다.
class StoreButtons extends StatelessWidget {
  const StoreButtons({super.key, this.onTap});

  final ValueChanged<Store>? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final s in Store.values) ...[
              if (s != Store.values.first) const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Semantics(
                  button: true,
                  child: GestureDetector(
                    onTap: () => onTap?.call(s),
                    behavior: HitTestBehavior.opaque,
                    child: SizedBox(
                      height: AppSpacing.minTouch,
                      child: Center(
                        child: Container(
                          height: AppSpacing.storeButtonHeight,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusInput,
                            ),
                            border: Border.all(color: AppColors.outline),
                          ),
                          child: Text(s.label, style: AppTypography.label),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          '쿠팡 파트너스 등 제휴 링크예요. 구매하면 앱이 일정액의 수수료를 받아요.',
          style: AppTypography.micro,
        ),
      ],
    );
  }
}
