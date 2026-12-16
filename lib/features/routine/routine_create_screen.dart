import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:homecleanhome/features/home/home_list.dart';
import 'package:homecleanhome/features/home/home_providers.dart';
import 'package:homecleanhome/features/routine/schedule.dart';
import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';
import 'package:homecleanhome/widgets/app_filter_chip.dart';
import 'package:homecleanhome/widgets/app_stepper.dart';
import 'package:homecleanhome/widgets/option_sheet.dart';
import 'package:homecleanhome/widgets/primary_button.dart';
import 'package:homecleanhome/widgets/screen_scaffold.dart';
import 'package:homecleanhome/widgets/section_header.dart';
import 'package:homecleanhome/widgets/segmented_control.dart';
import 'package:homecleanhome/widgets/setting_row.dart';
import 'package:homecleanhome/widgets/wheel_sheet.dart';

const _categoryLabels = ['청소', '소모품', '식물', '기타'];
const _units = [
  (label: '일', rule: RuleType.everyNDays, max: 365, suffix: '일마다'),
  (label: '주', rule: RuleType.everyNWeeks, max: 52, suffix: '주마다'),
  (label: '개월', rule: RuleType.everyNMonths, max: 24, suffix: '개월마다'),
];
const _advanceDays = [0, 1, 3];
const _advanceLabels = ['당일', '1일 전', '3일 전'];
const _nameMaxLength = 20;

// 템플릿 3개(docs/plans/2026-12-14-routine-create-screen.md). S07·온보딩과 공유할 때 옮긴다.
const _templates = [
  (
    chip: '욕실 배수구 2주',
    title: '욕실 배수구 청소',
    category: RoutineCategory.cleaning,
    space: '욕실',
    rule: RuleType.everyNWeeks,
    interval: 2,
  ),
  (
    chip: '정수기 필터 6개월',
    title: '정수기 필터 교체',
    category: RoutineCategory.supply,
    space: '주방',
    rule: RuleType.everyNMonths,
    interval: 6,
  ),
  (
    chip: '화분 7일',
    title: '화분 물 주기',
    category: RoutineCategory.plant,
    space: '거실',
    rule: RuleType.everyNDays,
    interval: 7,
  ),
];

bool _isValidUrl(String s) {
  final uri = Uri.tryParse(s);
  return uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty;
}

/// S05 루틴 등록. 저장하면 true 를 돌려주며 닫힌다.
/// [initial]을 주면 그 루틴의 수정 화면이 된다.
class RoutineCreateScreen extends ConsumerStatefulWidget {
  const RoutineCreateScreen({super.key, this.initial});

  final Routine? initial;

  @override
  ConsumerState<RoutineCreateScreen> createState() =>
      _RoutineCreateScreenState();
}

class _RoutineCreateScreenState extends ConsumerState<RoutineCreateScreen> {
  final _name = TextEditingController();
  final _memo = TextEditingController();
  final _url = TextEditingController();
  late DateTime _today;
  RoutineCategory _category = RoutineCategory.cleaning;
  String? _space;
  int _unit = 1; // _units 의 위치. 기본 "주"
  int _interval = 1;
  late DateTime _startDate;
  bool _notify = true;
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);
  int _advance = 0; // _advanceDays 의 위치
  int? _template;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _today = ref.read(todayProvider);
    _startDate = _today;
    if (widget.initial case final r?) {
      _name.text = r.title;
      _memo.text = r.memo ?? '';
      _url.text = r.purchaseUrl ?? '';
      _category = r.category;
      _space = r.space;
      _unit = _units
          .indexWhere((u) => u.rule == r.ruleType)
          .clamp(0, _units.length - 1);
      _interval = r.ruleInterval;
      _startDate = r.startDate;
      _notify = r.notifyEnabled;
      _time = TimeOfDay(
        hour: r.notifyTime.inHours,
        minute: r.notifyTime.inMinutes % 60,
      );
      _advance = _advanceDays.indexOf(r.notifyAdvanceDays).clamp(0, 2);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _memo.dispose();
    _url.dispose();
    super.dispose();
  }

  /// 필드를 바꾸는 모든 동작은 여기로. 바꿨다는 표시를 남기고 템플릿 선택을 푼다.
  void _edit(VoidCallback change) => setState(() {
    change();
    _dirty = true;
    _template = null;
  });

  void _applyTemplate(int i) {
    final t = _templates[i];
    final spaces = ref.read(spacesProvider);
    _edit(() {
      _name.text = t.title;
      _category = t.category;
      // 내 공간 목록에 없으면 비운다.
      _space = spaces.contains(t.space) ? t.space : null;
      _unit = _units.indexWhere((u) => u.rule == t.rule);
      _interval = t.interval;
    });
    _template = i; // _edit 이 푼 선택을 다시 건다.
  }

  String get _urlText => _url.text.trim();
  bool get _isSupply => _category == RoutineCategory.supply;
  bool get _urlInvalid =>
      _isSupply && _urlText.isNotEmpty && !_isValidUrl(_urlText);
  bool get _canSave =>
      _name.text.trim().isNotEmpty && _space != null && !_urlInvalid;

  void _save() {
    final memo = _memo.text.trim();
    final routine = Routine(
      id: widget.initial?.id ?? 'new-${DateTime.now().microsecondsSinceEpoch}',
      title: _name.text.trim(),
      space: _space!,
      category: _category,
      ruleType: _units[_unit].rule,
      ruleInterval: _interval,
      startDate: _startDate,
      notifyTime: Duration(hours: _time.hour, minutes: _time.minute),
      notifyEnabled: _notify,
      notifyAdvanceDays: _advanceDays[_advance],
      memo: memo.isEmpty ? null : memo,
      purchaseUrl: _isSupply && _urlText.isNotEmpty ? _urlText : null,
    );
    final tasks = ref.read(homeTasksProvider.notifier);
    widget.initial == null
        ? tasks.addRoutine(routine)
        : tasks.updateRoutine(routine);
    Navigator.of(context).pop(true);
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('작성 중인 내용을 버릴까요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('계속 쓰기'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('버리기'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  Future<void> _pickSpace() async {
    final picked = await showOptionSheet(
      context,
      title: '공간',
      options: ref.read(spacesProvider),
      selected: _space,
    );
    if (picked != null) _edit(() => _space = picked);
  }

  Future<void> _pickStartDate() async {
    // 수정할 때는 원래의 지난 시작일을 그대로 둘 수 있게 거기부터 고른다.
    final original = widget.initial?.startDate;
    final picked = await showDateWheelSheet(
      context,
      initial: _startDate,
      min: original != null && original.isBefore(_today) ? original : _today,
      max: DateTime(_today.year + 1, _today.month, _today.day),
    );
    if (picked != null) _edit(() => _startDate = dateOnly(picked));
  }

  Future<void> _pickTime() async {
    final picked = await showTimeWheelSheet(context, initial: _time);
    if (picked != null) _edit(() => _time = picked);
  }

  void _setUnit(int i) => _edit(() {
    _unit = i;
    if (_interval > _units[i].max) _interval = _units[i].max;
  });

  @override
  Widget build(BuildContext context) {
    final unit = _units[_unit];
    final preview = previewDueDates(
      ruleType: unit.rule,
      ruleInterval: _interval,
      startDate: _startDate,
    );

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: ScreenScaffold(
        header: _Header(
          isEditing: widget.initial != null,
          selectedTemplate: _template,
          onTemplate: _applyTemplate,
        ),
        bottomBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: PrimaryButton(
              label: '루틴 저장',
              onPressed: _canSave ? _save : null,
            ),
          ),
        ),
        body: ListView(
          children: [
            const SectionHeader('기본 정보'),
            _Padded(
              child: TextField(
                controller: _name,
                maxLength: _nameMaxLength,
                style: AppTypography.body,
                decoration: const InputDecoration(hintText: '루틴 이름'),
                onChanged: (_) => _edit(() {}),
              ),
            ),
            _Padded(
              child: SegmentedControl(
                labels: _categoryLabels,
                selectedIndex: _category.index,
                onChanged: (i) =>
                    _edit(() => _category = RoutineCategory.values[i]),
              ),
            ),
            SettingRow(
              label: '공간',
              value: _space ?? '선택해 주세요',
              onTap: _pickSpace,
            ),
            const SectionHeader('반복'),
            _Padded(
              child: SegmentedControl(
                labels: [for (final u in _units) u.label],
                selectedIndex: _unit,
                onChanged: _setUnit,
              ),
            ),
            _Padded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('주기', style: AppTypography.body),
                  AppStepper(
                    value: '$_interval${unit.suffix}',
                    onMinus: _interval > 1
                        ? () => _edit(() => _interval--)
                        : null,
                    onPlus: _interval < unit.max
                        ? () => _edit(() => _interval++)
                        : null,
                  ),
                ],
              ),
            ),
            SettingRow(
              label: '시작일',
              value: '${_startDate.month}월 ${_startDate.day}일',
              onTap: _pickStartDate,
            ),
            // 수정할 때의 예정일은 완료 기록에 달려 있어 시작일 기준 미리보기를 숨긴다.
            if (widget.initial == null)
              _Padded(
                child: Text(
                  '다음 예정일: ${preview.map((d) => '${d.month}월 ${d.day}일').join(', ')}',
                  style: AppTypography.caption,
                ),
              ),
            const SectionHeader('알림'),
            _Padded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('알림 받기', style: AppTypography.body),
                  Switch(
                    value: _notify,
                    activeTrackColor: AppColors.primary,
                    onChanged: (v) => _edit(() => _notify = v),
                  ),
                ],
              ),
            ),
            if (_notify) ...[
              SettingRow(
                label: '시간',
                value: timeLabel(
                  Duration(hours: _time.hour, minutes: _time.minute),
                ),
                onTap: _pickTime,
              ),
              _Padded(
                child: SegmentedControl(
                  labels: _advanceLabels,
                  selectedIndex: _advance,
                  onChanged: (i) => _edit(() => _advance = i),
                ),
              ),
            ],
            const SectionHeader('메모'),
            _Padded(
              child: TextField(
                controller: _memo,
                style: AppTypography.body,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: _isSupply ? '제품명, 필터 규격 등' : '메모',
                ),
                onChanged: (_) => _edit(() {}),
              ),
            ),
            if (_isSupply)
              _Padded(
                child: TextField(
                  controller: _url,
                  style: AppTypography.body,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    hintText: '구매 링크 (선택)',
                    errorText: _urlInvalid ? '링크 주소를 확인해 주세요' : null,
                  ),
                  onChanged: (_) => _edit(() {}),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

class _Padded extends StatelessWidget {
  const _Padded({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.screenPadding,
      0,
      AppSpacing.screenPadding,
      AppSpacing.sm,
    ),
    child: child,
  );
}

class _Header extends StatelessWidget {
  const _Header({
    required this.isEditing,
    required this.selectedTemplate,
    required this.onTemplate,
  });

  final bool isEditing;

  final int? selectedTemplate;
  final ValueChanged<int> onTemplate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: '뒤로',
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: Text(
                isEditing ? '루틴 수정' : '루틴 추가',
                textAlign: TextAlign.center,
                style: AppTypography.title,
              ),
            ),
            const SizedBox(width: AppSpacing.minTouch), // 제목을 가운데에 두는 빈칸
          ],
        ),
        // 템플릿은 입력한 값을 덮어쓰므로 새로 만들 때만.
        if (!isEditing) ...[
          const SizedBox(height: AppSpacing.sm),
          const Text('템플릿으로 시작하기', style: AppTypography.caption),
          AppFilterChipRow(
            labels: [for (final t in _templates) t.chip],
            selectedIndex: selectedTemplate ?? -1,
            onSelected: onTemplate,
            selectedColor: AppColors.primary,
          ),
        ],
      ],
    );
  }
}
