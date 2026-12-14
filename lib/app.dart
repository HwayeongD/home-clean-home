import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:homecleanhome/router.dart';
import 'package:homecleanhome/theme/app_theme.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'HOME CLEAN HOME',
      theme: AppTheme.light,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
