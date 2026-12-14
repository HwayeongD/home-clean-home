import 'package:flutter/material.dart';

import 'package:homecleanhome/router.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(title: 'HOME CLEAN HOME', routerConfig: router);
  }
}
