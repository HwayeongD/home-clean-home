import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';

const _minuteStep = 10;

/// 날짜 휠 시트. "완료"를 누르면 고른 날짜(시·분 0), 그냥 닫으면 null.
Future<DateTime?> showDateWheelSheet(
  BuildContext context, {
  required DateTime initial,
  required DateTime min,
  required DateTime max,
}) {
  final first = DateUtils.dateOnly(min);
  final last = DateUtils.dateOnly(max);
  var start = DateUtils.dateOnly(initial);
  // 휠은 범위를 벗어난 초기값을 받으면 에러가 난다.
  if (start.isBefore(first)) start = first;
  if (start.isAfter(last)) start = last;
  return _showWheelSheet(
    context,
    initial: start,
    min: first,
    max: last,
    mode: CupertinoDatePickerMode.date,
  );
}

/// 시간 휠 시트(10분 단위). "완료"를 누르면 고른 시간, 그냥 닫으면 null.
Future<TimeOfDay?> showTimeWheelSheet(
  BuildContext context, {
  required TimeOfDay initial,
}) async {
  final picked = await _showWheelSheet(
    context,
    // 날짜는 쓰지 않는다. 분은 10분 단위가 아니면 휠이 에러를 내서 내림한다.
    initial: DateTime(
      2000,
      1,
      1,
      initial.hour,
      initial.minute - initial.minute % _minuteStep,
    ),
    mode: CupertinoDatePickerMode.time,
  );
  return picked == null ? null : TimeOfDay.fromDateTime(picked);
}

Future<DateTime?> _showWheelSheet(
  BuildContext context, {
  required DateTime initial,
  required CupertinoDatePickerMode mode,
  DateTime? min,
  DateTime? max,
}) {
  var value = initial;
  return showModalBottomSheet<DateTime>(
    context: context,
    // 가로 화면에서도 휠이 잘리지 않게 기본 높이 제한(화면의 9/16)을 푼다.
    isScrollControlled: true,
    useSafeArea: true,
    builder:
        (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: _DoneButton(() => Navigator.pop(context, value)),
              ),
              Flexible(
                child: SizedBox(
                  height: AppSpacing.wheelHeight,
                  child: CupertinoTheme(
                    data: CupertinoThemeData(
                      textTheme: CupertinoTextThemeData(
                        dateTimePickerTextStyle: AppTypography.title.weight(
                          FontWeight.w500,
                        ),
                      ),
                    ),
                    child: CupertinoDatePicker(
                      mode: mode,
                      initialDateTime: initial,
                      minimumDate: min,
                      maximumDate: max,
                      minuteInterval: _minuteStep,
                      backgroundColor: AppColors.surface,
                      onDateTimeChanged: (v) => value = v,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
  );
}

class _DoneButton extends StatelessWidget {
  const _DoneButton(this.onTap);

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minWidth: AppSpacing.minTouch,
            minHeight: AppSpacing.minTouch,
          ),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.md,
            AppSpacing.screenPadding,
            AppSpacing.sm,
          ),
          child: Text(
            '완료',
            style: AppTypography.section.copyWith(color: AppColors.primary),
          ),
        ),
      ),
    );
  }
}
