import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';

enum CheckState { todo, overdue, done }

/// 체크 원. 기본 outline 테두리, 밀린 일 danger 테두리, 완료 primary 채움 + 흰 체크.
class CheckCircle extends StatelessWidget {
  const CheckCircle({super.key, required this.state, this.onTap});

  final CheckState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final done = state == CheckState.done;
    return Semantics(
      button: true,
      checked: done,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // 보이는 크기는 26, 터치 영역은 44
        child: SizedBox(
          width: AppSpacing.minTouch,
          height: AppSpacing.minTouch,
          child: Center(
            child: Container(
              width: AppSpacing.checkCircle,
              height: AppSpacing.checkCircle,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? AppColors.primary : Colors.transparent,
                border:
                    done
                        ? null
                        : Border.all(
                          width: AppSpacing.strokeBold,
                          color:
                              state == CheckState.overdue
                                  ? AppColors.danger
                                  : AppColors.outline,
                        ),
              ),
              child:
                  done
                      ? const Icon(
                        Icons.check,
                        size: AppSpacing.iconSmall,
                        color: AppColors.onPrimary,
                      )
                      : null,
            ),
          ),
        ),
      ),
    );
  }
}
