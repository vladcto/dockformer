import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../ui/buttons/app_button.dart';
import '../../../../ui/sheets/app_bottom_sheet.dart';

Future<bool> showConfirmDeleteSheet(BuildContext context, {required String name}) async {
  final r = await showAppBottomSheet<bool>(
    context: context,
    title: 'Удалить документ?',
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '"$name" и все распознанные поля будут удалены без возможности восстановления.',
          style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s4),
        AppButton(
          label: 'Удалить',
          fullWidth: true,
          danger: true,
          onPressed: () => Navigator.pop(ctx, true),
        ),
        const SizedBox(height: AppSpacing.s2),
        AppButton(
          label: 'Отмена',
          variant: AppButtonVariant.ghost,
          fullWidth: true,
          onPressed: () => Navigator.pop(ctx, false),
        ),
      ],
    ),
  );
  return r ?? false;
}
