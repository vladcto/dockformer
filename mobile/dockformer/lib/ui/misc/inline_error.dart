import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../buttons/app_button.dart';

class InlineError extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const InlineError({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.stateErrorSoft,
        borderRadius: AppRadii.mdR,
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.info, size: 20, color: AppColors.stateError),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodySm.copyWith(color: AppColors.stateError),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: AppSpacing.s2),
            AppButton(
              label: 'Повторить',
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.sm,
              onPressed: onRetry,
            ),
          ],
        ],
      ),
    );
  }
}
