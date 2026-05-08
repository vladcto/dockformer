import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import 'document_card.dart';
import '../badges/app_badge.dart';

class SelectableDocumentCard extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final String title;
  final String meta;
  final BadgeTone tone;
  final String? badgeLabel;

  const SelectableDocumentCard({
    super.key,
    required this.selected,
    required this.onTap,
    required this.title,
    required this.meta,
    required this.tone,
    this.badgeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: AppRadii.lgR,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.lgR,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.s3),
          decoration: BoxDecoration(
            color: selected ? AppColors.brandPrimarySoft : AppColors.surfacePage,
            borderRadius: AppRadii.lgR,
            border: Border.all(
              color: selected ? AppColors.brandPrimary : AppColors.borderDefault,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              _Checkbox(selected: selected),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: DocumentCard(
                  title: title,
                  meta: meta,
                  tone: tone,
                  badgeLabel: badgeLabel,
                  transparent: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Checkbox extends StatelessWidget {
  final bool selected;
  const _Checkbox({required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: selected ? AppColors.brandPrimary : AppColors.surfacePage,
        borderRadius: AppRadii.smR,
        border: Border.all(
          color: selected ? AppColors.brandPrimary : AppColors.borderStrong,
          width: 1,
        ),
      ),
      child: selected
          ? const Icon(LucideIcons.check, size: 16, color: AppColors.textInverse)
          : null,
    );
  }
}
