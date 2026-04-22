import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

class AppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBack;
  final Widget? trailing;
  final VoidCallback? onBack;

  const AppBarWidget({
    super.key,
    required this.title,
    this.showBack = false,
    this.trailing,
    this.onBack,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surfacePage,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      toolbarHeight: 56,
      automaticallyImplyLeading: false,
      surfaceTintColor: Colors.transparent,
      shape: const Border(
        bottom: BorderSide(color: AppColors.borderDefault, width: 1),
      ),
      leading: showBack
          ? IconButton(
              icon: const Icon(LucideIcons.chevronLeft,
                  color: AppColors.textPrimary),
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            )
          : null,
      title: Text(title, style: AppTypography.titleMd),
      centerTitle: true,
      actions: trailing == null
          ? null
          : [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Center(child: trailing!),
              ),
            ],
    );
  }
}
