import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:homecleanhome/app.dart';

void main() {
  // DB·timezone·알림 초기화는 4·5단계에서 여기에 추가한다.
  runApp(const ProviderScope(child: App()));
}
