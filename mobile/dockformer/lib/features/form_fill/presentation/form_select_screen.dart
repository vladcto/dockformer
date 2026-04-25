import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../ui/buttons/app_button.dart';
import '../../../ui/cards/selectable_document_card.dart';
import '../../../ui/misc/step_indicator.dart';
import '../../../ui/nav/app_bar_widget.dart';
import '../../documents/domain/document.dart';
import '../../documents/presentation/bloc/documents_list_cubit.dart';
import 'bloc/form_flow_cubit.dart';
import 'form_result_screen.dart';

class FormSelectScreen extends StatelessWidget {
  const FormSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FormFlowCubit, FormFlowState>(
      builder: (context, state) {
        return BlocBuilder<DocumentsListCubit, DocumentsListState>(
          builder: (context, docs) {
            final selectable = docs.items
                .where((d) => d.status == DocumentStatus.success)
                .toList();
            final selectedCount = state.selectedDocumentIds.length;
            final allSelected = selectable.isNotEmpty &&
                state.selectedDocumentIds.length == selectable.length;

            return Scaffold(
              appBar: AppBarWidget(
                title: 'Заполнить форму',
                showBack: true,
                trailing: AppButton(
                  label: allSelected ? 'Снять' : 'Все',
                  variant: AppButtonVariant.ghost,
                  size: AppButtonSize.sm,
                  onPressed: () {
                    final cubit = context.read<FormFlowCubit>();
                    if (allSelected) {
                      cubit.deselectAll();
                    } else {
                      cubit.selectAll(selectable.map((d) => d.id));
                    }
                  },
                ),
              ),
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const StepIndicator(
                        labels: ['Шаблон', 'Документы', 'Готово'],
                        current: 1,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      _TemplateChip(
                        name: state.template?.name ?? '',
                        onReplace: () {
                          context.read<FormFlowCubit>().clearTemplate();
                          Navigator.of(context).pop();
                        },
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Row(
                        children: [
                          Expanded(
                            child: Text('Из каких документов брать данные',
                                style: AppTypography.titleMd),
                          ),
                          Text(
                            'Выбрано: $selectedCount',
                            style: AppTypography.caption
                                .copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s3),
                      Expanded(
                        child: selectable.isEmpty
                            ? Center(
                                child: Text(
                                  'Нет распознанных документов',
                                  style: AppTypography.bodyMd
                                      .copyWith(color: AppColors.textSecondary),
                                ),
                              )
                            : ListView.separated(
                                itemCount: selectable.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: AppSpacing.s2),
                                itemBuilder: (_, i) {
                                  final d = selectable[i];
                                  final selected =
                                      state.selectedDocumentIds.contains(d.id);
                                  return SelectableDocumentCard(
                                    selected: selected,
                                    onTap: () => context
                                        .read<FormFlowCubit>()
                                        .toggleDocument(d.id),
                                    title: d.name,
                                    meta: formatDocumentMeta(
                                        fieldsCount: d.fields.length,
                                        createdAt: d.createdAt),
                                    tone: d.status.tone,
                                  );
                                },
                              ),
                      ),
                      const SizedBox(height: AppSpacing.s3),
                      if (state.submitting) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            Text(
                              'Заполняем шаблон · это может занять до минуты',
                              style: AppTypography.caption
                                  .copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s2),
                      ],
                      AppButton(
                        label: state.submitting
                            ? 'Заполняем…'
                            : 'Заполнить шаблон ($selectedCount)',
                        fullWidth: true,
                        loading: state.submitting,
                        onPressed: selectedCount == 0
                            ? null
                            : () async {
                                final ok = await context
                                    .read<FormFlowCubit>()
                                    .submit();
                                if (!context.mounted) return;
                                if (ok) {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                        builder: (_) => const FormResultScreen()),
                                  );
                                }
                              },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _TemplateChip extends StatelessWidget {
  final String name;
  final VoidCallback onReplace;
  const _TemplateChip({required this.name, required this.onReplace});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.stateSuccessSoft,
        borderRadius: AppRadii.mdR,
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.check, size: 20, color: AppColors.stateSuccess),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: AppTypography.bodySm
                        .copyWith(fontWeight: FontWeight.w600)),
                Text('Шаблон загружен',
                    style: AppTypography.caption
                        .copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          AppButton(
              label: 'Заменить',
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.sm,
              onPressed: onReplace),
        ],
      ),
    );
  }
}
