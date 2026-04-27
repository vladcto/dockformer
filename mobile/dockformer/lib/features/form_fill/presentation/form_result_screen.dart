import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:open_filex/open_filex.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../ui/badges/app_badge.dart';
import '../../../ui/buttons/app_button.dart';
import '../../../ui/misc/step_indicator.dart';
import '../../../ui/nav/app_bar_widget.dart';
import 'bloc/form_flow_cubit.dart';

class FormResultScreen extends StatefulWidget {
  const FormResultScreen({super.key});

  @override
  State<FormResultScreen> createState() => _FormResultScreenState();
}

class _FormResultScreenState extends State<FormResultScreen> {
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeAutoOpen());
  }

  Future<void> _maybeAutoOpen() async {
    if (_opened) return;
    final res = context.read<FormFlowCubit>().state.result;
    final path = res?.localPath;
    if (path == null) return;
    _opened = true;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Сохранено в Загрузки: ${res!.fileName}'),
          duration: const Duration(seconds: 4),
        ),
      );
    }
    await _openFileOrFolder(path);
  }

  /// Пытается открыть файл нативным просмотрщиком. Если на устройстве нет
  /// приложения, способного открыть .docx — открывает папку, где лежит файл,
  /// чтобы пользователь сам выбрал чем открыть.
  Future<void> _openFileOrFolder(String filePath) async {
    final res = await OpenFilex.open(filePath);
    if (res.type == ResultType.done) return;

    final dir = _parentDir(filePath);
    final dirRes = await OpenFilex.open(dir);
    if (!mounted) return;
    if (dirRes.type != ResultType.done) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось открыть файл: ${res.message}')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Открыл папку с файлом')),
      );
    }
  }

  String _parentDir(String filePath) {
    final i = filePath.lastIndexOf('/');
    return i == -1 ? filePath : filePath.substring(0, i);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FormFlowCubit, FormFlowState>(
      builder: (context, state) {
        final res = state.result;
        return Scaffold(
          appBar: const AppBarWidget(title: 'Заполнить форму', showBack: true),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: res == null
                  ? const SizedBox.shrink()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const StepIndicator(
                          labels: ['Шаблон', 'Документы', 'Готово'],
                          current: 2,
                        ),
                        const SizedBox(height: AppSpacing.s5),
                        Center(
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: const BoxDecoration(
                              color: AppColors.stateSuccessSoft,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(LucideIcons.check,
                                size: 40, color: AppColors.stateSuccess),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Text('Шаблон заполнен',
                            style: AppTypography.headingLg,
                            textAlign: TextAlign.center),
                        const SizedBox(height: AppSpacing.s2),
                        Text(
                          'Подставлено ${res.filledCount} из ${res.filledCount + res.missing.length} полей',
                          style: AppTypography.bodyMd
                              .copyWith(color: AppColors.textSecondary),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.s5),
                        Expanded(
                          child: ListView(
                            children: [
                              _Card(
                                title: 'Итог',
                                child: Column(
                                  children: [
                                    _Line(
                                      tone: BadgeTone.success,
                                      label: 'Заполнено',
                                      text: '${res.filledCount} полей',
                                    ),
                                    if (res.missing.isNotEmpty)
                                      _Line(
                                        tone: BadgeTone.warning,
                                        label: 'Пропущено',
                                        text:
                                            '${res.missing.length} полей: ${res.missing.join(', ')}',
                                      ),
                                    _Line(
                                      tone: BadgeTone.info,
                                      label: 'Файл',
                                      text: res.fileName,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        AppButton(
                          label: 'Открыть .docx',
                          fullWidth: true,
                          onPressed: () async {
                            final path = res.localPath;
                            if (path == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content:
                                        Text('Файл недоступен в mock-режиме')),
                              );
                              return;
                            }
                            await _openFileOrFolder(path);
                          },
                        ),
                        const SizedBox(height: AppSpacing.s2),
                        AppButton(
                          label: 'На главную',
                          variant: AppButtonVariant.ghost,
                          fullWidth: true,
                          onPressed: () {
                            context.read<FormFlowCubit>().reset();
                            Navigator.of(context).popUntil((r) => r.isFirst);
                          },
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

class _Card extends StatelessWidget {
  final String title;
  final Widget child;
  const _Card({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfacePage,
        borderRadius: AppRadii.lgR,
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  AppTypography.caption.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpacing.s2),
          child,
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final BadgeTone tone;
  final String label;
  final String text;
  const _Line({required this.tone, required this.label, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppBadge(tone: tone, label: label),
          const SizedBox(width: AppSpacing.s2),
          Expanded(child: Text(text, style: AppTypography.bodySm)),
        ],
      ),
    );
  }
}
