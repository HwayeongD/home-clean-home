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
  const StoreButtons({super.key, this.onTap, this.showNotice = true});

  final ValueChanged<Store>? onTap;

  /// 링크에 제휴 코드가 없으면 고지가 사실과 달라 끈다.
  final bool showNotice;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showNotice) ...[
          // 공정위 지침: 경제적 대가 표시는 추천 내용과 가까운 첫 부분에, "받을 수 있다"가 아닌 확정 표현으로.
          const Text(
            '아래 판매처 링크는 제휴 링크예요. 구매하시면 제휴 활동의 일환으로 앱이 일정액의 수수료를 제공받아요.',
            style: AppTypography.label,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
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
      ],
    );
  }
}
