import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:homecleanhome/features/home/home_screen.dart';
import 'package:homecleanhome/features/my/my_screen.dart';
import 'package:homecleanhome/features/routine/routine_list_screen.dart';
import 'package:homecleanhome/widgets/coming_soon_screen.dart';

/// 하단 탭 5개: 홈 · 루틴 · 꿀템 · 커뮤니티 · 마이 (docs/05-screens.md).
/// 꿀템·커뮤니티는 MVP에서 '준비 중' 화면.
final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          _TabShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/routines',
              builder: (context, state) => const RoutineListScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/goods',
              builder: (context, state) => const ComingSoonScreen(title: '꿀템'),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/community',
              builder: (context, state) =>
                  const ComingSoonScreen(title: '커뮤니티'),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/my', builder: (context, state) => const MyScreen()),
          ],
        ),
      ],
    ),
  ],
);

class _TabShell extends StatelessWidget {
  const _TabShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      // TODO(#2): 디자인 시스템 탭바로 교체한다.
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: '홈'),
          NavigationDestination(icon: Icon(Icons.checklist), label: '루틴'),
          NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined),
            label: '꿀템',
          ),
          NavigationDestination(
            icon: Icon(Icons.forum_outlined),
            label: '커뮤니티',
          ),
          NavigationDestination(icon: Icon(Icons.person_outline), label: '마이'),
        ],
      ),
    );
  }
}
