import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../ui/buttons/app_button.dart';
import '../../../ui/misc/step_indicator.dart';
import '../../../ui/nav/app_bar_widget.dart';
import 'bloc/form_flow_cubit.dart';
import 'form_select_screen.dart';

class FormUploadScreen extends StatelessWidget {
  const FormUploadScreen({super.key});

  Future<void> _pick(BuildContext context) async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['docx'],
    );
    final f = res?.files.single;
    if (f == null || !context.mounted) return;
    context
        .read<FormFlowCubit>()
        .setTemplate(FormTemplate(name: f.name, sizeBytes: f.size, path: f.path));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FormFlowCubit, FormFlowState>(
      builder: (context, state) {
        final template = state.template;
        return Scaffold(
          appBar: const AppBarWidget(title: 'Заполнить форму', showBack: true),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const StepIndicator(
                    labels: ['Шаблон', 'Документы', 'Готово'],
                    current: 0,
                  ),
                  const SizedBox(height: AppSpacing.s5),
                  Text('Загрузите .docx-шаблон', style: AppTypography.headingMd),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    'Подставим значения из ваших сохранённых документов в шаблон.',
                    style: AppTypography.bodyMd
                        .copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  GestureDetector(
                    onTap: () => _pick(context),
                    child: Container(
                      height: 200,
                      decoration: BoxDecoration(
                        color: AppColors.surfacePage,
                        borderRadius: AppRadii.lgR,
                        border: Border.all(
                            color: AppColors.borderStrong,
                            style: BorderStyle.solid,
                            width: 1.5),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(LucideIcons.upload,
                              size: 48, color: AppColors.brandPrimary),
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            template?.name ?? 'Выберите .docx-шаблон',
                            style: AppTypography.bodyMd,
                          ),
                          const SizedBox(height: AppSpacing.s1),
                          Text(
                            'До 10 МБ · только формат .docx',
                            style: AppTypography.caption
                                .copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  const Spacer(),
                  AppButton(
                    label: 'Загрузить шаблон',
                    fullWidth: true,
                    onPressed: template == null
                        ? null
                        : () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const FormSelectScreen()),
                            ),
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
