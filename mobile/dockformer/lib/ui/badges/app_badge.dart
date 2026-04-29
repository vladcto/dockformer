import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

enum BadgeTone { success, warning, error, info, neutral }

class AppBadge extends StatelessWidget {
  final BadgeTone tone;
  final String label;

  const AppBadge({super.key, required this.tone, required this.label});

  static String defaultLabel(BadgeTone t) {
    switch (t) {
      case BadgeTone.success:
        return 'Готово';
      case BadgeTone.warning:
        return 'Обработка';
      case BadgeTone.error:
        return 'Ошибка';
      case BadgeTone.info:
        return 'Новый';
      case BadgeTone.neutral:
        return 'Черновик';
    }
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      BadgeTone.success => (AppColors.stateSuccessSoft, AppColors.stateSuccess),
      BadgeTone.warning => (AppColors.stateWarningSoft, AppColors.stateWarning),
      BadgeTone.error => (AppColors.stateErrorSoft, AppColors.stateError),
      BadgeTone.info => (AppColors.stateInfoSoft, AppColors.stateInfo),
      BadgeTone.neutral => (AppColors.stateNeutralSoft, AppColors.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3, vertical: AppSpacing.s1),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadii.pillR),
      child: Text(label, style: AppTypography.caption.copyWith(color: fg)),
    );
  }
}
