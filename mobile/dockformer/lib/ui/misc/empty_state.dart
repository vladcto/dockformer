import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../buttons/app_button.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final Color? iconBg;
  final Color? iconColor;
  final String title;
  final String? description;
  final String? ctaLabel;
  final VoidCallback? onCta;

  const EmptyState({
    super.key,
    required this.icon,
    this.iconBg,
    this.iconColor,
    required this.title,
    this.description,
    this.ctaLabel,
    this.onCta,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: iconBg ?? AppColors.surfaceSubtle,
            borderRadius: AppRadii.lgR,
          ),
          child: Icon(icon, size: 40, color: iconColor ?? AppColors.textTertiary),
        ),
        const SizedBox(height: AppSpacing.s5),
        Text(title, style: AppTypography.headingMd, textAlign: TextAlign.center),
        if (description != null) ...[
          const SizedBox(height: AppSpacing.s2),
          Text(description!,
              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center),
        ],
        if (ctaLabel != null && onCta != null) ...[
          const SizedBox(height: AppSpacing.s4),
          AppButton(label: ctaLabel!, onPressed: onCta),
        ],
      ],
    );
  }
}
