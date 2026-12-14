import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';

/// 모든 탭 화면의 뼈대: 위 연한 영역(header) + 흰 시트(body) + 하단 탭바.
class ScreenScaffold extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final top = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.lg,
        AppSpacing.screenPadding,
        AppSpacing.lg,
      ),
      // 큰 글자에서 위 영역이 화면을 다 차지하지 않게 200%까지만 따라간다.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 2,
        child: header,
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
        child: body,
      ),
    );
    // 글자가 크면 더 일찍 "낮은 화면"으로 본다.
    final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.5);

    return Scaffold(
      backgroundColor: AppColors.bg,
      floatingActionButton: fab,
      bottomNavigationBar: bottomBar,
      body: SafeArea(
        bottom: bottomBar == null,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxHeight <
                AppSpacing.shortScreenHeight * textScale) {
              // 가로·분할 화면: 위 영역이 목록과 함께 올라간다.
              return NestedScrollView(
                headerSliverBuilder:
                    (context, _) => [SliverToBoxAdapter(child: top)],
                body: sheet,
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [top, Expanded(child: sheet)],
            );
          },
        ),
      ),
    );
  }
}
