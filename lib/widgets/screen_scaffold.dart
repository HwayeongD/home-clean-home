import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';

/// 모든 탭 화면의 뼈대: 위 연한 영역(header) + 흰 시트(body) + 하단 탭바.
class ScreenScaffold extends StatefulWidget {
  const ScreenScaffold({
    super.key,
    required this.header,
    required this.body,
    this.bottomBar,
    this.fab,
  });

  final Widget header;
  final Widget body;
  final Widget? bottomBar;
  final Widget? fab;

  @override
  State<ScreenScaffold> createState() => _ScreenScaffoldState();
}

class _ScreenScaffoldState extends State<ScreenScaffold> {
  // 키보드·회전으로 위 영역이 옮겨져도 입력창의 내용과 포커스가 유지되게 한다.
  final _topKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final top = Padding(
      key: _topKey,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.lg,
        AppSpacing.screenPadding,
        AppSpacing.lg,
      ),
      // 큰 글자에서 위 영역이 화면을 다 차지하지 않게 200%까지만 따라간다.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 2,
        child: widget.header,
      ),
    );
    final sheet = DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
        child: widget.body,
      ),
    );
    // 글자가 크면 더 일찍 "낮은 화면"으로 본다.
    final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.5);

    return Scaffold(
      backgroundColor: AppColors.bg,
      floatingActionButton: widget.fab,
      bottomNavigationBar: widget.bottomBar,
      body: SafeArea(
        bottom: widget.bottomBar == null,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // 가로·분할·키보드로 낮아지면 위 영역이 목록과 함께 올라간다.
            final isShort =
                constraints.maxHeight <
                AppSpacing.shortScreenHeight * textScale;
            // 본문은 항상 같은 자리에 둔다. 스크롤 목록을 다른 스크롤 구조로 옮기면 오류가 난다.
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isShort) const SizedBox.shrink() else top,
                Expanded(
                  child: NestedScrollView(
                    headerSliverBuilder:
                        (context, _) => [
                          if (isShort) SliverToBoxAdapter(child: top),
                        ],
                    body: sheet,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
