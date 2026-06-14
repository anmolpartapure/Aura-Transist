import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class NeonButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isSecondary;
  final Widget? prefixIcon;

  const NeonButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isSecondary = false,
    this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = isSecondary ? AppColors.surface : AppColors.accentCyan;
    final Color foregroundColor = isSecondary ? AppColors.accentCyan : AppColors.bgDark;

    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: isSecondary
                ? BorderSide(color: AppColors.accentCyan.withAlpha(77), width: 1.5)
                : BorderSide.none,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (prefixIcon != null) ...[
              prefixIcon!,
              const SizedBox(width: 10),
            ],
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
