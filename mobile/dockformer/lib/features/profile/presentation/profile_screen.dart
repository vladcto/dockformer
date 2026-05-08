import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../ui/buttons/app_button.dart';
import '../../../ui/nav/app_bar_widget.dart';
import '../../auth/presentation/bloc/auth_cubit.dart';
import '../../documents/presentation/bloc/documents_list_cubit.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppBarWidget(title: 'Профиль'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: BlocBuilder<AuthCubit, AuthState>(
            builder: (context, auth) {
              final email = auth is AuthAuthenticated ? auth.session.email : '—';
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AccountCard(email: email),
                  const SizedBox(height: AppSpacing.s4),
                  BlocBuilder<DocumentsListCubit, DocumentsListState>(
                    builder: (_, state) {
                      final docs = state.items.length;
                      final fields = state.items
                          .fold<int>(0, (acc, d) => acc + d.fields.length);
                      return _StatsCard(
                          docs: docs.toString(), fields: fields.toString());
                    },
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  _ActionList(
                    items: const [
                      ('О приложении', LucideIcons.info),
                    ],
                    onTap: (label) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Поставьте зачет :3')));
                    },
                  ),
                  const SizedBox(height: AppSpacing.s5),
                  AppButton(
                    label: 'Выйти из аккаунта',
                    variant: AppButtonVariant.ghost,
                    fullWidth: true,
                    danger: true,
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Выйти?'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Отмена')),
                            TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Выйти')),
                          ],
                        ),
                      );
                      if (ok == true && context.mounted) {
                        await context.read<AuthCubit>().logout();
                      }
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final String email;
  const _AccountCard({required this.email});

  @override
  Widget build(BuildContext context) {
    final initials = email.contains('@')
        ? email.substring(0, 2).toUpperCase()
        : (email.length >= 2 ? email.substring(0, 2) : email).toUpperCase();
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfacePage,
        borderRadius: AppRadii.lgR,
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.brandPrimarySoft,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(initials,
                style:
                    AppTypography.titleMd.copyWith(color: AppColors.brandPrimary)),
          ),
          const SizedBox(width: AppSpacing.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(email, style: AppTypography.titleMd),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  final String docs;
  final String fields;
  const _StatsCard({required this.docs, required this.fields});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfacePage,
        borderRadius: AppRadii.lgR,
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _Cell(value: docs, label: 'Документов'),
            const VerticalDivider(width: 1, color: AppColors.borderDefault),
            _Cell(value: fields, label: 'Полей'),
          ],
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  final String value;
  final String label;
  const _Cell({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: AppTypography.headingMd),
          const SizedBox(height: 2),
          Text(label,
              style:
                  AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _ActionList extends StatelessWidget {
  final List<(String, IconData)> items;
  final ValueChanged<String> onTap;
  const _ActionList({required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfacePage,
        borderRadius: AppRadii.lgR,
        border: Border.all(color: AppColors.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.borderDefault),
            InkWell(
              onTap: () => onTap(items[i].$1),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s4, vertical: AppSpacing.s4),
                child: Row(
                  children: [
                    Icon(items[i].$2, size: 20, color: AppColors.textSecondary),
                    const SizedBox(width: AppSpacing.s3),
                    Expanded(
                        child: Text(items[i].$1, style: AppTypography.bodyMd)),
                    const Icon(LucideIcons.chevronRight,
                        size: 20, color: AppColors.textTertiary),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
