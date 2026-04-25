import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

class StepIndicator extends StatelessWidget {
  final List<String> labels;
  final int current; // 0-based

  const StepIndicator({super.key, required this.labels, required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < labels.length; i++) ...[
          Expanded(child: _Chip(index: i, label: labels[i], current: current)),
          if (i != labels.length - 1) const SizedBox(width: AppSpacing.s2),
        ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final int index;
  final String label;
  final int current;
  const _Chip({required this.index, required this.label, required this.current});

  @override
  Widget build(BuildContext context) {
    final state = index < current
        ? _S.done
        : index == current
            ? _S.active
            : _S.future;

    Color bg;
    Color fg;
    BoxBorder? border;
    Widget leading;

    switch (state) {
      case _S.active:
        bg = AppColors.brandPrimarySoft;
        fg = AppColors.brandPrimary;
        leading = Text('${index + 1}', style: AppTypography.caption.copyWith(color: fg));
        break;
      case _S.future:
        bg = AppColors.surfacePage;
        fg = AppColors.textSecondary;
        border = Border.all(color: AppColors.borderDefault);
        leading = Text('${index + 1}', style: AppTypography.caption.copyWith(color: fg));
        break;
      case _S.done:
        bg = AppColors.stateSuccessSoft;
        fg = AppColors.stateSuccess;
        leading = const Icon(LucideIcons.check, size: 14, color: AppColors.stateSuccess);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3, vertical: AppSpacing.s2),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadii.pillR, border: border),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          leading,
          const SizedBox(width: AppSpacing.s1),
          Flexible(
            child: Text(
              label,
              style: AppTypography.caption.copyWith(color: fg),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

enum _S { active, future, done }
