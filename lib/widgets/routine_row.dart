import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';
import 'package:homecleanhome/widgets/check_circle.dart';
import 'package:homecleanhome/widgets/completion_burst.dart';

/// 체크 원 + 제목/메타 + 오른쪽 보조 정보. 시트 안 목록의 한 줄.
/// [onPostpone]/[onSkip] 을 주면 스와이프로 미루기(←)·건너뛰기(→)를 할 수 있다.
class RoutineRow extends StatelessWidget {
  const RoutineRow({
    super.key,
    required this.title,
    this.meta,
    this.state = CheckState.todo,
    this.leading,
    this.trailingText,
    this.trailing,
    this.onCheck,
    this.onTap,
    this.onPostpone,
    this.onSkip,
  });

  final String title;
  final String? meta;
  final CheckState state;
  final Widget? leading; // 있으면 체크 원 대신 보인다(다가오는 일의 D-day 배지)
  final String? trailingText; // 예: "오전 9:00", "할 때 됐어요"
  final Widget? trailing; // 예: DdayBadge
  final VoidCallback? onCheck;
  final VoidCallback? onTap;
  final VoidCallback? onPostpone;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    // 같은 제목이 있어도 구분되도록, 스와이프 행은 RoutineRow(key: ValueKey(routine.id))로 쓴다.
    assert(
      (onPostpone == null && onSkip == null) || key != null,
      'RoutineRow with onSkip/onPostpone needs a key',
    );
    final done = state == CheckState.done;
    // 글자가 크면 오른쪽 정보가 제목 자리를 뺏으므로 제목 아래로 내린다.
    final isLargeText = MediaQuery.textScalerOf(context).scale(1) > 1.5;
    final extras = <Widget>[
      if (trailingText case final t?)
        Text(
          t,
          style: state == CheckState.overdue
              ? AppTypography.caption
                    .copyWith(color: AppColors.danger)
                    .weight(FontWeight.w700)
              : AppTypography.caption,
        ),
      if (trailing case final w?) w,
    ];
    final row = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(bottom: BorderSide(color: AppColors.surfaceMuted)),
        ),
        padding: const EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.screenPadding,
        ),
        child: Row(
          children: [
            if (leading case final w?)
              // 글자가 커지면 배지가 넓어질 수 있게 최소 폭만 준다.
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: AppSpacing.minTouch,
                ),
                child: Center(widthFactor: 1, child: w),
              )
            else
              CheckCircle(state: state, onTap: onCheck, label: title),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.rowPaddingV,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 완료 모션이 끝날 때 취소선. 처음부터 완료면 바로 긋는다.
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: done ? 1 : 0),
                      duration: done && !MediaQuery.disableAnimationsOf(context)
                          ? CompletionBurst.duration
                          : Duration.zero,
                      builder: (context, t, _) => Text(
                        title,
                        style: AppTypography.body.copyWith(
                          color: t == 1
                              ? AppColors.textTertiary
                              : AppColors.textPrimary,
                          decoration: t == 1
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                    if (meta case final m?)
                      Text(m, style: AppTypography.caption),
                    if (isLargeText) ...extras,
                  ],
                ),
              ),
            ),
            if (!isLargeText) ...extras,
          ],
        ),
      ),
    );
    // 완료하면 밀기가 꺼진다. key가 있는 행은 구조를 유지해야 완료 모션이 이어진다.
    final canSwipe = onPostpone != null || onSkip != null;
    if (!canSwipe && key == null) return row;

    return Dismissible(
      // 위 assert가 개발 중에 잡는다. 릴리스에서 키가 없어도 죽지 않게 하는 안전망.
      key: key ?? UniqueKey(),
      direction: !canSwipe
          ? DismissDirection.none
          : onPostpone != null && onSkip != null
          ? DismissDirection.horizontal
          : onSkip != null
          ? DismissDirection.startToEnd
          : DismissDirection.endToStart,
      background: const _SwipeLabel('건너뛰기', Alignment.centerLeft),
      secondaryBackground: const _SwipeLabel('내일로 미루기', Alignment.centerRight),
      // 목록에서 지우지 않고 콜백만 부른다(실제 처리는 화면/Provider 몫).
      confirmDismiss: (direction) async {
        (direction == DismissDirection.startToEnd ? onSkip : onPostpone)
            ?.call();
        return false;
      },
      child: row,
    );
  }
}

class _SwipeLabel extends StatelessWidget {
  const _SwipeLabel(this.text, this.alignment);

  final String text;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.lavenderSoft,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
      child: Text(
        text,
        style: AppTypography.label.copyWith(color: AppColors.lavenderText),
      ),
    );
  }
}
