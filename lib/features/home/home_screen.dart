import 'package:material_ui/material_ui.dart';

/// S03 임시 화면. 제목만 있다(UI 이슈에서 채운다).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('홈')));
  }
}
