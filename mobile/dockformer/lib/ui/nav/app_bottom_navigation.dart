import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

enum AppTab { home, docs, profile }

class AppBottomNavigation extends StatelessWidget {
  final AppTab activeTab;
  final ValueChanged<AppTab> onTabSelected;

  const AppBottomNavigation({
    super.key,
    required this.activeTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 88,
      decoration: const BoxDecoration(
        color: AppColors.surfacePage,
        border: Border(top: BorderSide(color: AppColors.borderDefault, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _Item(
              icon: LucideIcons.home,
              label: 'Главная',
              active: activeTab == AppTab.home,
              onTap: () => onTabSelected(AppTab.home),
            ),
            _Item(
              icon: LucideIcons.files,
              label: 'Документы',
              active: activeTab == AppTab.docs,
              onTap: () => onTabSelected(AppTab.docs),
            ),
            _Item(
              icon: LucideIcons.userCircle,
              label: 'Профиль',
              active: activeTab == AppTab.profile,
              onTap: () => onTabSelected(AppTab.profile),
            ),
          ],
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _Item({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.brandPrimary : AppColors.textTertiary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(label, style: AppTypography.caption.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
