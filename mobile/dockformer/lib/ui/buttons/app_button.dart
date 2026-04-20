import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

enum AppButtonVariant { primary, secondary, ghost }

enum AppButtonSize { md, sm }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool fullWidth;
  final bool loading;
  final bool danger;
  final IconData? leadingIcon;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.fullWidth = false,
    this.loading = false,
    this.danger = false,
    this.leadingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || loading;

    Color bg;
    Color fg;
    Color? borderColor;

    switch (variant) {
      case AppButtonVariant.primary:
        bg = danger ? AppColors.stateError : AppColors.brandPrimary;
        fg = AppColors.textInverse;
        borderColor = null;
        break;
      case AppButtonVariant.secondary:
        bg = AppColors.surfacePage;
        fg = AppColors.textPrimary;
        borderColor = AppColors.borderDefault;
        break;
      case AppButtonVariant.ghost:
        bg = Colors.transparent;
        fg = danger ? AppColors.stateError : AppColors.textBrand;
        borderColor = null;
        break;
    }

    final minH = size == AppButtonSize.md ? 48.0 : 36.0;
    final padH = size == AppButtonSize.md ? AppSpacing.s5 : AppSpacing.s4;
    final textStyle = (size == AppButtonSize.md
            ? AppTypography.titleMd
            : AppTypography.labelMd)
        .copyWith(color: fg);

    Widget content;
    if (loading) {
      content = SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
      );
    } else {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingIcon != null) ...[
            Icon(leadingIcon, size: 18, color: fg),
            const SizedBox(width: AppSpacing.s2),
          ],
          Text(label, style: textStyle),
        ],
      );
    }

    final box = Material(
      color: bg,
      borderRadius: AppRadii.mdR,
      child: InkWell(
        onTap: disabled ? null : onPressed,
        borderRadius: AppRadii.mdR,
        child: Container(
          constraints: BoxConstraints(minHeight: minH),
          padding: EdgeInsets.symmetric(horizontal: padH),
          decoration: BoxDecoration(
            borderRadius: AppRadii.mdR,
            border: borderColor != null
                ? Border.all(color: borderColor, width: 1)
                : null,
          ),
          alignment: Alignment.center,
          child: content,
        ),
      ),
    );

    final wrapped = Opacity(opacity: disabled && !loading ? 0.5 : 1.0, child: box);
    return fullWidth ? SizedBox(width: double.infinity, child: wrapped) : wrapped;
  }
}
