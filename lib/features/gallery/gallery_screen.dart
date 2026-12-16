import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';
import 'package:homecleanhome/widgets/app_filter_chip.dart';
import 'package:homecleanhome/widgets/app_stepper.dart';
import 'package:homecleanhome/widgets/app_tab_bar.dart';
import 'package:homecleanhome/widgets/check_circle.dart';
import 'package:homecleanhome/widgets/dday_badge.dart';
import 'package:homecleanhome/widgets/empty_illustration.dart';
import 'package:homecleanhome/widgets/fab.dart';
import 'package:homecleanhome/widgets/option_sheet.dart';
import 'package:homecleanhome/widgets/outline_pill_button.dart';
import 'package:homecleanhome/widgets/primary_button.dart';
import 'package:homecleanhome/widgets/progress_summary.dart';
import 'package:homecleanhome/widgets/routine_row.dart';
import 'package:homecleanhome/widgets/screen_scaffold.dart';
import 'package:homecleanhome/widgets/search_field.dart';
import 'package:homecleanhome/widgets/section_header.dart';
import 'package:homecleanhome/widgets/segmented_control.dart';
import 'package:homecleanhome/widgets/setting_row.dart';
import 'package:homecleanhome/widgets/store_buttons.dart';
import 'package:homecleanhome/widgets/wheel_sheet.dart';

const _tabs = [
  AppTabItem(label: '홈', icon: Icons.home_outlined),
  AppTabItem(label: '루틴', icon: Icons.checklist),
  AppTabItem(label: '꿀템', icon: Icons.lightbulb_outline),
  AppTabItem(label: '커뮤니티', icon: Icons.forum_outlined),
  AppTabItem(label: '마이', icon: Icons.person_outline),
];

/// 개발용: 모든 공통 컴포넌트를 상태별로 한곳에 보여준다. 경로 /gallery.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  var _tab = 0;
  var _chip = 0;
  var _segment = 0;
  var _weeks = 2;
  var _date = DateTime.now();
  var _time = const TimeOfDay(hour: 9, minute: 0);
  String? _space;
  var _done = false;

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDateWheelSheet(
      context,
      initial: _date,
      min: today,
      max: DateTime(today.year + 1, today.month, today.day),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimeWheelSheet(context, initial: _time);
    if (picked != null && mounted) setState(() => _time = picked);
  }

  Future<void> _pickSpace() async {
    final picked = await showOptionSheet(
      context,
      title: '공간',
      options: const ['거실', '주방', '욕실', '침실'],
      selected: _space,
    );
    if (picked != null && mounted) setState(() => _space = picked);
  }

  @override
  Widget build(BuildContext context) {
    return ScreenScaffold(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('컴포넌트 갤러리', style: AppTypography.display),
          const SizedBox(height: AppSpacing.md),
          const ProgressSummary(done: 2, total: 5, streakDays: 12),
          const SizedBox(height: AppSpacing.md),
          AppFilterChipRow(
            labels: const ['전체', '청소', '소모품', '식물'],
            selectedIndex: _chip,
            onSelected: (i) => setState(() => _chip = i),
          ),
        ],
      ),
      bottomBar: AppTabBar(
        items: _tabs,
        selectedIndex: _tab,
        onSelected: (i) => setState(() => _tab = i),
      ),
      fab: const Fab(onPressed: _noop),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const SectionHeader('오늘', trailing: '3개'),
          const RoutineRow(
            title: '욕실 청소',
            meta: '욕실 · 2주마다',
            trailingText: '할 때 됐어요',
            state: CheckState.overdue,
          ),
          const RoutineRow(
            title: '식물 물주기',
            meta: '거실 · 3일마다',
            trailingText: '오전 9:00',
          ),
          const RoutineRow(
            title: '정수기 필터 교체',
            meta: '주방 · 6개월마다',
            trailing: DdayBadge('D-3'),
          ),
          RoutineRow(
            key: const ValueKey('burst'),
            title: '눌러서 완료해 보세요',
            meta: '완료 모션',
            state: _done ? CheckState.done : CheckState.todo,
            onCheck: () => setState(() => _done = !_done),
          ),
          const RoutineRow(
            title: '침구 세탁',
            meta: '침실 · 매주 일요일',
            state: CheckState.done,
          ),
          const RoutineRow(
            key: ValueKey('swipe'),
            title: '스와이프 (좌우로 밀어보세요)',
            meta: '건너뛰기 · 내일로 미루기',
            onSkip: _noop,
            onPostpone: _noop,
          ),
          const _Band(),
          const SectionHeader('체크 원 · 배지'),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                CheckCircle(state: CheckState.todo),
                CheckCircle(state: CheckState.overdue),
                CheckCircle(state: CheckState.done),
                SizedBox(width: AppSpacing.lg),
                DdayBadge('D-3'),
                SizedBox(width: AppSpacing.sm),
                DdayBadge('D-12'),
                SizedBox(width: AppSpacing.sm),
                DdayBadge('오늘'),
              ],
            ),
          ),
          const _Band(),
          const SectionHeader('선택 · 입력'),
          _Pad(
            SegmentedControl(
              labels: const ['목록', '달력'],
              selectedIndex: _segment,
              onChanged: (i) => setState(() => _segment = i),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const _Pad(SearchField(hint: '루틴 검색')),
          const SizedBox(height: AppSpacing.sm),
          _Pad(
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('반복 주기', style: AppTypography.body),
                AppStepper(
                  value: '$_weeks주마다',
                  onMinus: _weeks > 1 ? () => setState(() => _weeks--) : null,
                  onPlus: () => setState(() => _weeks++),
                ),
              ],
            ),
          ),
          const _Band(),
          const SectionHeader('설정 행'),
          SettingRow(
            label: '시작일',
            value: '${_date.month}월 ${_date.day}일',
            onTap: _pickDate,
          ),
          SettingRow(
            label: '알림 시간',
            value: MaterialLocalizations.of(context).formatTimeOfDay(_time),
            onTap: _pickTime,
          ),
          SettingRow(
            label: '공간',
            value: _space ?? '선택해 주세요',
            onTap: _pickSpace,
          ),
          const SettingRow(label: '방해금지', onTap: _noop),
          const _Band(),
          const SectionHeader('버튼'),
          const _Pad(PrimaryButton(label: '루틴 추가', onPressed: _noop)),
          const SizedBox(height: AppSpacing.sm),
          const _Pad(PrimaryButton(label: '비활성')),
          const SizedBox(height: AppSpacing.sm),
          const _Pad(
            Row(
              children: [
                OutlinePillButton(label: '필터 보기', onPressed: _noop),
                SizedBox(width: AppSpacing.sm),
                OutlinePillButton(label: '+ 루틴으로 추가', onPressed: _noop),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const _Pad(
            Align(
              alignment: Alignment.centerLeft,
              child: Fab(onPressed: _noop, label: '글쓰기'),
            ),
          ),
          const _Band(),
          const SectionHeader('빈 화면 일러스트'),
          const EmptyIllustration(IllustrationKind.allDone, message: '푹 쉬세요.'),
          const EmptyIllustration(
            IllustrationKind.noRoutine,
            title: '집에 맞는 루틴부터 채워 볼까요?',
            message: '+ 버튼으로 루틴을 추가해 보세요.',
          ),
          const _Band(),
          const SectionHeader('판매처'),
          const _Pad(StoreButtons()),
          const SizedBox(height: AppSpacing.xxl * 3),
        ],
      ),
    );
  }
}

void _noop() {}

class _Pad extends StatelessWidget {
  const _Pad(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
    child: child,
  );
}

/// 묶음 구분 띠(bg 색 8px).
class _Band extends StatelessWidget {
  const _Band();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: AppSpacing.dividerBand,
    child: ColoredBox(color: AppColors.bg),
  );
}
