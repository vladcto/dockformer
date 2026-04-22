import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../badges/app_badge.dart';

class DocumentCard extends StatelessWidget {
  final String title;
  final String meta;
  final BadgeTone tone;
  final String? badgeLabel;
  final VoidCallback? onTap;
  final bool transparent;

  const DocumentCard({
    super.key,
    required this.title,
    required this.meta,
    required this.tone,
    this.badgeLabel,
    this.onTap,
    this.transparent = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: transparent ? Colors.transparent : AppColors.surfacePage,
        borderRadius: AppRadii.lgR,
        border: transparent
            ? null
            : Border.all(color: AppColors.borderDefault, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: AppRadii.smR,
            ),
            child: const Icon(LucideIcons.fileText, size: 28, color: AppColors.textTertiary),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: AppTypography.titleMd,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.s1),
                Text(
                  meta,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          AppBadge(tone: tone, label: badgeLabel ?? AppBadge.defaultLabel(tone)),
        ],
      ),
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      borderRadius: AppRadii.lgR,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.lgR,
        child: content,
      ),
    );
  }
}
