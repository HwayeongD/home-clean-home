import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:homecleanhome/features/home/home_providers.dart';
import 'package:homecleanhome/features/onboarding/presets.dart';
import 'package:homecleanhome/features/routine/schedule.dart';
import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';
import 'package:homecleanhome/widgets/outline_pill_button.dart';
import 'package:homecleanhome/widgets/primary_button.dart';
import 'package:homecleanhome/widgets/screen_scaffold.dart';
import 'package:homecleanhome/widgets/section_header.dart';

const _intro = [
  (icon: Icons.event_repeat, text: '집안 관리 주기를\n기억해 드려요'),
  (icon: Icons.checklist, text: '청소·소모품·식물을\n한 목록에서'),
  (icon: Icons.notifications_none, text: '밀려도 괜찮아요,\n할 때 알려드려요'),
];

const _houses = [
  (type: HouseType.oneRoom, label: '원룸'),
  (type: HouseType.twoRoom, label: '투룸'),
  (type: HouseType.threeRoom, label: '3룸 이상'),
];

const _titles = ['어떤 집에 사세요?', '관리할 공간을 골라 주세요', '기본 루틴을 골라 주세요'];

/// S01 온보딩: 소개(0) → 집 형태(1) → 공간(2) → 기본 루틴(3).
/// 선택은 모두 이 화면이 들고 있어 뒤로 가도 남는다.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  PageController _pages = PageController();
  int _step = 0;
  int _page = 0;
  HouseType? _house;
  final _custom = <String>[];
  Set<String> _checked = {};

  /// 기본값에서 바꾼 루틴 스위치.
  final _toggled = <Preset, bool>{};

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  List<String> get _spaces => [
    for (final s in [...presetSpaces, ..._custom])
      if (_checked.contains(s)) s,
  ];

  List<Preset> get _presets => [
    for (final p in presets)
      if (_checked.contains(p.space)) p,
  ];

  bool _isOn(Preset p) => _toggled[p] ?? p.enabled;

  VoidCallback? get _onNext => switch (_step) {
    0 when _page < _intro.length - 1 => () => _goPage(_page + 1),
    0 => () => setState(() => _step = 1),
    1 when _house == null => null,
    2 when _checked.isEmpty => null,
    3 => _finish,
    _ => () => setState(() => _step++),
  };

  void _goPage(int page) => _pages.animateToPage(
    page,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  void _back() {
    if (_step == 0) {
      _goPage(_page - 1);
    } else {
      setState(() {
        // 소개로 돌아갈 때는 보던 장(마지막)에서 다시 시작한다.
        if (_step == 1) {
          _pages.dispose();
          _pages = PageController(initialPage: _page);
        }
        _step--;
      });
    }
  }

  void _selectHouse(HouseType type) {
    if (type == _house) return;
    // 집 형태를 바꾸면 체크만 기본값으로. 직접 추가한 공간은 체크 상태를 유지한다.
    setState(() {
      _house = type;
      _checked = {...defaultSpaces(type), ..._custom.where(_checked.contains)};
    });
  }

  Future<void> _addSpace() async {
    var text = '';
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        // 키보드가 뜬 낮은 화면에서 넘치지 않게.
        scrollable: true,
        title: const Text('공간 직접 추가'),
        content: TextField(
          autofocus: true,
          maxLength: 10,
          decoration: const InputDecoration(hintText: '공간 이름'),
          onChanged: (v) => text = v,
          onSubmitted: (v) => Navigator.of(context).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(text),
            child: const Text('추가'),
          ),
        ],
      ),
    );
    final space = name?.trim() ?? '';
    // '전체'는 홈의 공간 필터 이름이라 쓸 수 없다.
    if (space.isEmpty || space == '전체' || !mounted) return;
    setState(() {
      if (!presetSpaces.contains(space) && !_custom.contains(space)) {
        _custom.add(space);
      }
      _checked.add(space);
    });
  }

  void _finish() {
    ref
        .read(homeTasksProvider.notifier)
        .replaceAll(
          _spaces,
          presetRoutines(_presets.where(_isOn), ref.read(todayProvider)),
        );
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final canGoBack = _step > 0 || _page > 0;
    return PopScope(
      canPop: !canGoBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: ScreenScaffold(
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: AppSpacing.minTouch,
              child: Row(
                children: [
                  if (canGoBack)
                    IconButton(
                      tooltip: '뒤로',
                      padding: EdgeInsets.zero,
                      alignment: Alignment.centerLeft,
                      onPressed: _back,
                      icon: const Icon(Icons.arrow_back_ios_new),
                    ),
                  const Spacer(),
                  if (_step == 0)
                    TextButton(
                      onPressed: () => context.go('/home'),
                      child: const Text('건너뛰기'),
                    ),
                ],
              ),
            ),
            Text(
              _step == 0 ? 'HOME CLEAN HOME' : _titles[_step - 1],
              style: AppTypography.display,
            ),
          ],
        ),
        bottomBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: PrimaryButton(
              label: _step == 3 ? '시작하기' : '다음',
              onPressed: _onNext,
            ),
          ),
        ),
        // 단계마다 key를 달리해 스크롤 위치가 섞이지 않게 한다.
        body: Material(
          key: ValueKey(_step),
          type: MaterialType.transparency,
          child: switch (_step) {
            0 => _introPages(),
            1 => _houseList(),
            2 => _spaceList(),
            _ => _routineList(),
          },
        ),
      ),
    );
  }

  Widget _introPages() => Column(
    children: [
      Expanded(
        child: PageView(
          controller: _pages,
          onPageChanged: (i) => setState(() => _page = i),
          children: [
            for (final page in _intro)
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.screenPadding),
                  child: Column(
                    children: [
                      Icon(page.icon, size: 96, color: AppColors.primary),
                      const SizedBox(height: AppSpacing.xxl),
                      Text(
                        page.text,
                        textAlign: TextAlign.center,
                        style: AppTypography.title,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      Semantics(
        label: '${_intro.length}장 중 ${_page + 1}장',
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _intro.length; i++)
              Container(
                width: AppSpacing.sm,
                height: AppSpacing.sm,
                margin: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == _page ? AppColors.primary : AppColors.outline,
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.md),
    ],
  );

  Widget _houseList() => ListView(
    children: [
      for (final h in _houses)
        ListTile(
          title: Text(h.label, style: AppTypography.body),
          selected: h.type == _house,
          trailing: h.type == _house
              ? const Icon(Icons.check, color: AppColors.primary)
              : null,
          shape: _divider,
          contentPadding: _rowPadding,
          onTap: () => _selectHouse(h.type),
        ),
    ],
  );

  Widget _spaceList() => ListView(
    children: [
      for (final space in [...presetSpaces, ..._custom])
        CheckboxListTile(
          title: Text(space, style: AppTypography.body),
          value: _checked.contains(space),
          controlAffinity: ListTileControlAffinity.leading,
          shape: _divider,
          contentPadding: _rowPadding,
          onChanged: (on) => setState(
            () => on! ? _checked.add(space) : _checked.remove(space),
          ),
        ),
      Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Align(
          alignment: Alignment.centerLeft,
          child: OutlinePillButton(label: '직접 추가', onPressed: _addSpace),
        ),
      ),
    ],
  );

  Widget _routineList() {
    final shown = _presets;
    if (shown.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: const [
          Text(
            '고른 공간에는 기본 루틴이 없어요. 홈에서 직접 추가할 수 있어요.',
            style: AppTypography.bodyRegular,
          ),
        ],
      );
    }
    return ListView(
      children: [
        for (final space in _spaces)
          if (shown.any((p) => p.space == space)) ...[
            SectionHeader(space),
            for (final p in shown.where((p) => p.space == space))
              SwitchListTile(
                title: Text(p.title, style: AppTypography.body),
                subtitle: Text(_periodLabel(p), style: AppTypography.caption),
                value: _isOn(p),
                shape: _divider,
                contentPadding: _rowPadding,
                onChanged: (on) => setState(() => _toggled[p] = on),
              ),
          ],
      ],
    );
  }
}

const _rowPadding = EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding);
const _divider = Border(bottom: BorderSide(color: AppColors.surfaceMuted));

String _periodLabel(Preset p) => p.ruleType == RuleType.everyNMonths
    ? '${p.interval}개월마다'
    : '${p.interval}주마다';
