import 'package:flutter/painting.dart';

/// 색 토큰. docs/04-design-system.md 와 같은 값. 그린·틸 계열 금지.
abstract final class AppColors {
  static const primary = Color(0xFF2D5BD7);
  static const primaryPressed = Color(0xFF2249B0);
  static const lavender = Color(0xFF8E7CE0);
  // 일러스트 면·완료 모션 거품 전용. 텍스트·테두리·UI 상태에는 쓰지 않는다.
  static const lavenderMid = Color(0xFFC9BEF3);
  static const lavenderSoft = Color(0xFFEFEBFC);
  static const lavenderTrack = Color(0xFFE5E0FA);
  static const lavenderBorder = Color(0xFFD6CDF5);
  static const lavenderText = Color(0xFF5B47B8);
  static const bg = Color(0xFFF6F7FC);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFECEEF6);
  static const border = Color(0xFFE3E6F0);
  static const textPrimary = Color(0xFF1B2033);
  static const textSecondary = Color(0xFF5B6275);
  static const textTertiary = Color(0xFF8A90A2);
  static const outline = Color(0xFFD5DAE6);
  static const danger = Color(0xFFA3243B);
  static const onPrimary = Color(0xFFFFFFFF);
  // FAB 그림자 전용 (primary 30%)
  static const fabShadow = Color(0x4D2D5BD7);
}
