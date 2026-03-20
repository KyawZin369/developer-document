import 'package:flutter/material.dart';
import 'app_theme.dart';

class AppStyles {
  static BoxDecoration neumorphicCard({
    Color? color,
    double borderRadius = 24,
    List<BoxShadow>? shadows,
  }) {
    return BoxDecoration(
      color: color ?? AppColors.surface,
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: shadows ?? [
        BoxShadow(
          color: AppColors.cardShadow,
          blurRadius: 12,
          offset: const Offset(0, 4),
          spreadRadius: 0,
        ),
      ],
    );
  }

  static BoxDecoration primaryCard({double borderRadius = 24}) {
    return BoxDecoration(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.4),
          blurRadius: 12,
          offset: const Offset(0, 4),
          spreadRadius: 0,
        ),
      ],
    );
  }

  static BoxDecoration pillButton({
    required bool isSelected,
    Color? selectedColor,
  }) {
    return BoxDecoration(
      color: isSelected ? (selectedColor ?? AppColors.primary) : AppColors.textLight.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(20),
    );
  }
}
