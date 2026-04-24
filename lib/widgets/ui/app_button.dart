import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum AppButtonVariant { primary, secondary, danger, ghost }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isActive = false,
    this.fullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isActive;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final bg = _bg;
    final fg = _fg;
    final border = _border;

    Widget child = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 15, color: fg),
          const SizedBox(width: 6),
        ],
        Text(
          label,
          style: TextStyle(
            color: fg,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: fullWidth ? double.infinity : null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(8),
              border: border != null
                  ? Border.all(color: border, width: 1)
                  : null,
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Color get _bg {
    if (isActive) return AppColors.sidebarActive;
    switch (variant) {
      case AppButtonVariant.primary:
        return AppColors.btnPrimary;
      case AppButtonVariant.secondary:
        return AppColors.sidebarHover;
      case AppButtonVariant.danger:
        return AppColors.btnDanger;
      case AppButtonVariant.ghost:
        return Colors.transparent;
    }
  }

  Color get _fg {
    switch (variant) {
      case AppButtonVariant.primary:
        return AppColors.btnPrimaryText;
      case AppButtonVariant.secondary:
        return AppColors.sidebarText;
      case AppButtonVariant.danger:
        return AppColors.btnDangerText;
      case AppButtonVariant.ghost:
        return isActive ? AppColors.sidebarText : AppColors.sidebarMuted;
    }
  }

  Color? get _border {
    switch (variant) {
      case AppButtonVariant.ghost:
        return isActive ? AppColors.sidebarBorder : null;
      default:
        return null;
    }
  }
}
