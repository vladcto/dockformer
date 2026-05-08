import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    barrierColor: AppColors.overlay,
    useSafeArea: true,
    builder: (ctx) => AppBottomSheetContent(
      title: title,
      subtitle: subtitle,
      child: builder(ctx),
    ),
  );
}

class AppBottomSheetContent extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const AppBottomSheetContent({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    // viewInsetsOf слушает только viewInsets — обновится при появлении клавиатуры.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      // reverse: контент приклеен к низу, при overflow листается вверх.
      reverse: true,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.s4),
          decoration: const BoxDecoration(
            color: AppColors.surfacePage,
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderStrong,
                      borderRadius: AppRadii.pillR,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(title, style: AppTypography.headingMd),
                if (subtitle != null) ...[
                  const SizedBox(height: AppSpacing.s2),
                  Text(subtitle!,
                      style: AppTypography.bodyMd
                          .copyWith(color: AppColors.textSecondary)),
                ],
                const SizedBox(height: AppSpacing.s4),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
