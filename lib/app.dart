import 'package:material_ui/material_ui.dart';

import 'package:homecleanhome/router.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'HOME CLEAN HOME',
      debugShowCheckedModeBanner: false,
      // TODO(#2): docs/04-design-system.md 토큰으로 만든 AppTheme으로 바꾼다.
      theme: ThemeData(),
      routerConfig: appRouter,
    );
  }
}
