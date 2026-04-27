import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../ui/badges/app_badge.dart';
import '../../../ui/buttons/app_button.dart';
import '../../../ui/misc/empty_state.dart';
import '../../../ui/nav/app_bar_widget.dart';
import '../data/documents_repository.dart';
import '../domain/document.dart';
import 'bloc/result_fields_cubit.dart';
import 'widgets/edit_field_sheet.dart';

class ResultFieldsScreen extends StatelessWidget {
  final Document document;
  const ResultFieldsScreen({super.key, required this.document});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          ResultFieldsCubit(ctx.read<DocumentsRepository>())..initWithDocument(document),
      child: const _View(),
    );
  }
}

class _View extends StatelessWidget {
  const _View();

  Future<void> _editField(BuildContext context, int index) async {
    final cubit = context.read<ResultFieldsCubit>();
    final field = cubit.state.fields[index];
    final res = await showEditFieldSheet(context, initial: field);
    if (res == null) return;
    if (res.action == FieldSheetAction.delete) {
      cubit.deleteField(index);
    } else if (res.field != null) {
      cubit.updateField(index, res.field!);
    }
  }

  Future<void> _addField(BuildContext context) async {
    final cubit = context.read<ResultFieldsCubit>();
    final res = await showEditFieldSheet(context);
    if (res?.field != null) cubit.addField(res!.field!);
  }

  Future<void> _save(BuildContext context) async {
    final ok = await context.read<ResultFieldsCubit>().save();
    if (!context.mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Документ сохранён')));
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ResultFieldsCubit, ResultFieldsState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBarWidget(
            title: 'Результаты',
            showBack: true,
            trailing: AppButton(
              label: 'Добавить',
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.sm,
              onPressed: () => _addField(context),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.s3),
                    decoration: BoxDecoration(
                      color: AppColors.stateSuccessSoft,
                      borderRadius: AppRadii.mdR,
                    ),
                    child: Row(
                      children: [
                        const AppBadge(tone: BadgeTone.success, label: 'Готово'),
                        const SizedBox(width: AppSpacing.s2),
                        Expanded(
                          child: Text(
                            'Распознано ${state.fields.length} полей. Проверьте значения.',
                            style: AppTypography.caption
                                .copyWith(color: AppColors.stateSuccess),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Expanded(
                    child: state.fields.isEmpty
                        ? EmptyState(
                            icon: LucideIcons.info,
                            title: 'Поля не извлечены',
                            description: 'Добавьте поле вручную.',
                            ctaLabel: 'Добавить вручную',
                            onCta: () => _addField(context),
                          )
                        : ListView.separated(
                            itemCount: state.fields.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: AppSpacing.s2),
                            itemBuilder: (_, i) {
                              final f = state.fields[i];
                              return Material(
                                color: AppColors.surfacePage,
                                borderRadius: AppRadii.mdR,
                                child: InkWell(
                                  borderRadius: AppRadii.mdR,
                                  onTap: () => _editField(context, i),
                                  child: Container(
                                    padding: const EdgeInsets.all(AppSpacing.s3),
                                    decoration: BoxDecoration(
                                      borderRadius: AppRadii.mdR,
                                      border: Border.all(
                                          color: AppColors.borderDefault),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                f.key,
                                                style: AppTypography.caption.copyWith(
                                                    color: AppColors.textSecondary),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(f.value, style: AppTypography.bodyMd),
                                            ],
                                          ),
                                        ),
                                        const Icon(LucideIcons.pencil,
                                            size: 20,
                                            color: AppColors.textTertiary),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  AppButton(
                    label: 'Сохранить документ',
                    fullWidth: true,
                    loading: state.saving,
                    onPressed: state.saving ? null : () => _save(context),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
