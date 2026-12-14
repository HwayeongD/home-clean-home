import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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

final router = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder:
          (context, state, shell) => Scaffold(
            body: shell,
            bottomNavigationBar: NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: shell.goBranch,
              destinations: [
                for (final t in _tabs)
                  NavigationDestination(icon: Icon(t.icon), label: t.label),
              ],
            ),
          ),
      branches: [
        for (final t in _tabs)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: t.path,
                builder:
                    (context, state) =>
                        _TabPlaceholder(t.label, isComingSoon: t.soon),
              ),
            ],
          ),
      ],
    ),
  ],
);
