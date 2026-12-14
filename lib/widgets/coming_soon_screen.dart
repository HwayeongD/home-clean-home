import 'package:material_ui/material_ui.dart';

/// MVP 이후에 열 탭(꿀템·커뮤니티)의 '준비 중' 화면.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(child: Text('준비 중이에요')),
    );
  }
}
