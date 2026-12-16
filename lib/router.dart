import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:homecleanhome/features/gallery/gallery_screen.dart';
import 'package:homecleanhome/features/home/home_list.dart';
import 'package:homecleanhome/features/home/home_screen.dart';
import 'package:homecleanhome/features/onboarding/onboarding_screen.dart';
import 'package:homecleanhome/features/routine/routine_create_screen.dart';
import 'package:homecleanhome/features/routine/routine_detail_screen.dart';
import 'package:homecleanhome/features/routine/routine_list_screen.dart';
import 'package:homecleanhome/widgets/app_tab_bar.dart';

// 임시 화면: 탭마다 제목만 보인다. 실제 화면은 이후 이슈에서 교체한다.
class _TabPlaceholder extends StatelessWidget {
  const _TabPlaceholder(this.title, {this.isComingSoon = false});

  final String title;
  final bool isComingSoon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text(isComingSoon ? '$title\n준비 중' : title)),
    );
  }
}

const _tabs = [
  (path: '/home', label: '홈', icon: Icons.home_outlined, soon: false),
  (path: '/routines', label: '루틴', icon: Icons.checklist, soon: false),
  (path: '/items', label: '꿀템', icon: Icons.lightbulb_outline, soon: true),
  (path: '/community', label: '커뮤니티', icon: Icons.forum_outlined, soon: true),
  (path: '/my', label: '마이', icon: Icons.person_outline, soon: false),
];

// shortcut: DB가 없어 켤 때마다 온보딩부터. DB 연결 때 "처음 한 번만"으로 바꾼다.
// 테스트는 '/home'으로 바꿔 홈에서 시작한다.
final startLocationProvider = Provider<String>((ref) => '/onboarding');

// Provider로 만들어 ProviderScope마다 새 라우터가 생기게 한다(테스트끼리 탭 상태가 섞이지 않음).
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: ref.watch(startLocationProvider),
    routes: [
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      // 개발용 컴포넌트 갤러리(탭 밖). 릴리스 빌드에는 등록되지 않는다.
      if (kDebugMode)
        GoRoute(path: '/gallery', builder: (_, _) => const GalleryScreen()),
      // 탭바 없는 전체 화면. 저장하면 true 로 닫힌다.
      GoRoute(
        path: '/routines/new',
        builder: (_, _) => const RoutineCreateScreen(),
      ),
      // 고칠 루틴은 extra로 받는다.
      GoRoute(
        path: '/routines/:id/edit',
        builder: (_, state) =>
            RoutineCreateScreen(initial: state.extra! as Routine),
      ),
      GoRoute(
        path: '/routines/:id',
        builder: (_, state) =>
            RoutineDetailScreen(routineId: state.pathParameters['id']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => Scaffold(
          body: shell,
          bottomNavigationBar: AppTabBar(
            selectedIndex: shell.currentIndex,
            onSelected: shell.goBranch,
            items: [
              for (final t in _tabs) AppTabItem(label: t.label, icon: t.icon),
            ],
          ),
        ),
        branches: [
          for (final t in _tabs)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: t.path,
                  builder: (context, state) => switch (t.path) {
                    '/home' => const HomeScreen(),
                    '/routines' => const RoutineListScreen(),
                    _ => _TabPlaceholder(t.label, isComingSoon: t.soon),
                  },
                ),
              ],
            ),
        ],
      ),
    ],
  );
});
