import 'package:flutter/material.dart';

import 'package:homecleanhome/theme/app_colors.dart';
import 'package:homecleanhome/theme/app_spacing.dart';
import 'package:homecleanhome/theme/app_typography.dart';

/// 주 버튼. [onPressed] 가 null 이면 비활성. 누르는 동안 primaryPressed 색.
class PrimaryButton extends StatefulWidget {
  const PrimaryButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _isPressed = false;

  void _setPressed(bool value) => setState(() => _isPressed = value);

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        onTap: widget.onPressed,
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        child: Container(
          height: AppSpacing.primaryButtonHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color:
                !enabled
                    ? AppColors.outline
                    : _isPressed
                    ? AppColors.primaryPressed
                    : AppColors.primary,
            borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          ),
          child: Text(
            widget.label,
            style: AppTypography.title.copyWith(color: AppColors.onPrimary),
          ),
        ),
      ),
    );
  }
}
