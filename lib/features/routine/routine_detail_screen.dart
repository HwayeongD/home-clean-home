import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:homecleanhome/features/home/home_list.dart';
import 'package:homecleanhome/features/home/home_providers.dart';
import 'package:homecleanhome/features/home/home_task_row.dart';
import 'package:homecleanhome/features/routine/schedule.dart';
import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';
import 'package:homecleanhome/widgets/option_sheet.dart';
import 'package:homecleanhome/widgets/outline_pill_button.dart';
import 'package:homecleanhome/widgets/primary_button.dart';
import 'package:homecleanhome/widgets/screen_scaffold.dart';
import 'package:homecleanhome/widgets/section_header.dart';
import 'package:homecleanhome/widgets/store_buttons.dart';
import 'package:homecleanhome/widgets/wheel_sheet.dart';

/// 외부 링크 열기. 테스트에서 바꿔 끼운다.
final openUrlProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (url) => launchUrl(url, mode: LaunchMode.externalApplication),
);

/// 구매 링크가 없을 때 여는 판매처 검색 결과.
Uri storeSearchUrl(Store store, String query) => switch (store) {
  Store.coupang => Uri.https('www.coupang.com', '/np/search', {'q': query}),
  Store.naver => Uri.https('search.shopping.naver.com', '/search/all', {
    'query': query,
  }),
  Store.ohouse => Uri.https('ohou.se', '/productions/feed', {'query': query}),
};

/// 올해가 아니면 연도를 붙인다.
String _date(DateTime d, DateTime today) =>
    '${d.year == today.year ? '' : '${d.year}년 '}${d.month}월 ${d.day}일';

/// S06 루틴 상세 · 기록.
class RoutineDetailScreen extends StatelessWidget {
  const RoutineDetailScreen({super.key, required this.routineId});

  final String routineId;

  @override
  Widget build(BuildContext context) {
    // 스낵바가 이 화면에만 뜨고, 화면을 닫으면 '되돌리기'도 함께 사라지게.
    return ScaffoldMessenger(child: _DetailView(routineId));
  }
}

class _DetailView extends ConsumerStatefulWidget {
  const _DetailView(this.routineId);

  final String routineId;

  @override
  ConsumerState<_DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends ConsumerState<_DetailView> {
  RoutineDetail? _last;

  @override
  Widget build(BuildContext context) {
    // 삭제하고 화면이 닫히는 동안에는 마지막 내용을 그대로 보여준다.
    final detail = _last =
        ref.watch(routineDetailProvider(widget.routineId)) ?? _last;
    if (detail == null) {
      return const ScreenScaffold(
        header: _TopBar(''),
        body: Center(child: Text('없는 루틴이에요', style: AppTypography.bodyRegular)),
      );
    }
    final today = ref.watch(todayProvider);
    return ScreenScaffold(
      header: _Header(detail),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          const SectionHeader('기록'),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              0,
              AppSpacing.screenPadding,
              AppSpacing.sm,
            ),
            child: Text(switch (detail.averageDays) {
              null => '두 번 이상 완료하면 평균을 알려드려요',
              final days => '평균 $days일마다',
            }, style: AppTypography.caption),
          ),
          if (detail.history.isEmpty)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.screenPadding),
              child: Text('아직 기록이 없어요', style: AppTypography.bodyRegular),
            ),
          for (final task in detail.history) _HistoryRow(task, today),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow(this.task, this.today);

  final RoutineTask task;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final date = task.recordDate;
    final skipped = task.status == TaskStatus.skipped;
    final style = skipped
        ? AppTypography.body.copyWith(color: AppColors.textTertiary)
        : AppTypography.body;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.rowPaddingV,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.surfaceMuted)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(_date(date, today), style: style)),
          Text(skipped ? '건너뜀' : '완료', style: style),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar(this.title, {this.onMore});

  final String title;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: '뒤로',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.title,
          ),
        ),
        if (onMore == null)
          const SizedBox(width: AppSpacing.minTouch) // 제목을 가운데에 두는 빈칸
        else
          IconButton(
            tooltip: '더보기',
            icon: const Icon(Icons.more_horiz),
            onPressed: onMore,
          ),
      ],
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header(this.detail);

  final RoutineDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final routine = detail.routine;
    final open = detail.openTask;
    final doneToday = detail.doneToday;
    final range = detail.pastDoneRange;
    final tasks = ref.read(homeTasksProvider.notifier);
    final late = overdueDays(open.dueDate, today);
    // 예정일 전의 일을 미루면 내일이 아니라 예정일 다음 날로 간다.
    final isAhead = open.dueDate.isAfter(today);

    void notify(String message, [VoidCallback? undo]) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            action: undo == null
                ? null
                : SnackBarAction(label: '되돌리기', onPressed: undo),
          ),
        );
    }

    void complete() {
      tasks.toggleDone(open.id);
      notify('완료했어요', () {
        // 이미 취소한 뒤라면 다시 완료하지 않는다.
        final now = ref.read(routineDetailProvider(routine.id));
        if (now?.doneToday?.id == open.id) tasks.toggleDone(open.id);
      });
    }

    void cancel() {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      tasks.toggleDone(doneToday!.id);
    }

    Future<void> completeOnPast() async {
      final picked = await showDateWheelSheet(
        context,
        initial: range!.last,
        min: range.first,
        max: range.last,
      );
      if (picked == null || !context.mounted) return;
      notify(
        '${_date(picked, today)}에 완료했어요',
        tasks.completeOn(open.id, picked),
      );
    }

    Future<void> openLink(Uri? url) async {
      var opened = false;
      try {
        if (url != null) opened = await ref.read(openUrlProvider)(url);
      } catch (_) {
        // 기기에 링크를 열 앱이 없는 경우 등. 아래에서 알린다.
      }
      if (!opened && context.mounted) notify('링크를 열 수 없어요');
    }

    Future<void> buy() async {
      if (routine.purchaseUrl case final link?) {
        return openLink(Uri.tryParse(link));
      }
      final store = await showModalBottomSheet<Store>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('어디에서 찾아볼까요?', style: AppTypography.title),
                const SizedBox(height: AppSpacing.md),
                // 제휴 코드를 붙이기 전이라 고지를 숨긴다. 붙일 때 showNotice를 지운다.
                StoreButtons(
                  showNotice: false,
                  onTap: (s) => Navigator.of(context).pop(s),
                ),
              ],
            ),
          ),
        ),
      );
      if (store != null) await openLink(storeSearchUrl(store, routine.title));
    }

    Future<void> edit() async {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      final saved = await context.push<bool>(
        '/routines/${routine.id}/edit',
        extra: routine,
      );
      if (saved == true && context.mounted) notify('루틴을 수정했어요');
    }

    Future<void> delete() async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('루틴을 삭제할까요?'),
          content: const Text('기록도 함께 지워져요'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              child: const Text('삭제'),
            ),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
      // 들어온 화면(홈 또는 루틴 목록)으로.
      context.canPop() ? context.pop() : context.go('/home');
      tasks.deleteRoutine(routine.id);
    }

    Future<void> more() async {
      final picked = await showOptionSheet(
        context,
        title: routine.title,
        options: const ['수정', '삭제'],
      );
      if (!context.mounted) return;
      if (picked == '수정') await edit();
      if (picked == '삭제') await delete();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TopBar(routine.title, onMore: more),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${routine.space} · ${ruleLabel(routine)}',
          textAlign: TextAlign.center,
          style: AppTypography.caption,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '다음 예정일: ${_date(open.dueDate, today)}'
          '${late > 0 ? ' · $late일 지났어요' : ''}',
          textAlign: TextAlign.center,
          style: AppTypography.body,
        ),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: doneToday == null ? '완료' : '오늘 완료했어요',
          onPressed: doneToday == null ? complete : cancel,
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.sm,
          children: [
            _Action('지난 날짜로 완료', range == null ? null : completeOnPast),
            _Action(
              isAhead ? '하루 미루기' : '내일로 미루기',
              doneToday != null
                  ? null
                  : () => notify(
                      isAhead ? '하루 미뤘어요' : '내일로 미뤘어요',
                      tasks.postpone(open.id),
                    ),
            ),
            _Action(
              '건너뛰기',
              doneToday != null
                  ? null
                  : () => notify('건너뛰었어요', tasks.skip(open.id)),
            ),
            if (routine.category == RoutineCategory.supply)
              _Action('바로 구매', buy),
          ],
        ),
      ],
    );
  }
}

/// 보조 버튼. 못 누를 때는 흐리게 보인다.
class _Action extends StatelessWidget {
  const _Action(this.label, this.onPressed);

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      enabled: onPressed != null,
      child: Opacity(
        opacity: onPressed == null ? 0.4 : 1,
        child: OutlinePillButton(label: label, onPressed: onPressed),
      ),
    );
  }
}
