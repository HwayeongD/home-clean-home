import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/widgets/completion_burst.dart';

enum CheckState { todo, overdue, done }

/// 체크 원. 기본 outline 테두리, 밀린 일 danger 테두리, 완료 primary 채움 + 흰 체크.
class CheckCircle extends StatelessWidget {
  const CheckCircle({super.key, required this.state, this.onTap, this.label});

  final CheckState state;
  final VoidCallback? onTap;
  final String? label; // 스크린 리더가 어떤 루틴인지 읽도록. RoutineRow 가 제목을 넘긴다.

  @override
  Widget build(BuildContext context) {
    final done = state == CheckState.done;
    return Semantics(
      button: true,
      checked: done,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap == null
            ? null
            : () {
                if (!done) HapticFeedback.lightImpact();
                onTap!();
              },
        // 보이는 크기는 26, 터치 영역은 44
        child: SizedBox(
          width: AppSpacing.minTouch,
          height: AppSpacing.minTouch,
          child: Center(
            child: CompletionBurst(done: done, builder: _circle),
          ),
        ),
      ),
    );
  }

  Widget _circle(bool filled) => Container(
    width: AppSpacing.checkCircle,
    height: AppSpacing.checkCircle,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: filled ? AppColors.primary : Colors.transparent,
      border: filled
          ? null
          : Border.all(
              width: AppSpacing.strokeBold,
              color: state == CheckState.overdue
                  ? AppColors.danger
                  : AppColors.outline,
            ),
    ),
    child: filled
        ? const Icon(
            Icons.check,
            size: AppSpacing.iconSmall,
            color: AppColors.onPrimary,
          )
        : null,
  );
}
