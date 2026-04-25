import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../ui/buttons/app_button.dart';
import '../../../ui/nav/app_bar_widget.dart';
import '../data/documents_repository.dart';
import 'bloc/upload_cubit.dart';
import 'result_fields_screen.dart';

class ProcessingScreen extends StatelessWidget {
  final String documentId;
  const ProcessingScreen({super.key, required this.documentId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => UploadCubit(
        repo: ctx.read<DocumentsRepository>(),
        documentId: documentId,
      ),
      child: const _ProcessingView(),
    );
  }
}

class _ProcessingView extends StatelessWidget {
  const _ProcessingView();

  Future<bool> _confirmCancel(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Отменить распознавание?'),
        content: const Text('Документ будет удалён.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Нет')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Да')),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UploadCubit, UploadState>(
      listener: (context, state) {
        if (state is UploadDone) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => ResultFieldsScreen(document: state.document),
            ),
          );
        }
      },
      builder: (context, state) {
        return PopScope(
          canPop: false,
          child: Scaffold(
            appBar: const AppBarWidget(title: ''),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s4),
                child: Column(
                  children: [
                    const Spacer(),
                    if (state is UploadFailed)
                      _ErrorHero(message: state.message)
                    else
                      const _SpinnerHero(),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      state is UploadFailed
                          ? 'Не удалось распознать'
                          : 'Распознаём документ',
                      style: AppTypography.headingMd,
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      state is UploadFailed
                          ? state.message
                          : 'Обычно занимает до 30 секунд. Не сворачивайте приложение.',
                      style: AppTypography.bodyMd
                          .copyWith(color: AppColors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.s5),
                    if (state is UploadProcessing) ...[
                      Container(
                        width: 280,
                        height: 6,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSubtle,
                          borderRadius: AppRadii.pillR,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: state.progress,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.brandPrimary,
                                borderRadius: AppRadii.pillR,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        'Шаг 2 из 3 · Извлечение полей',
                        style: AppTypography.caption
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                    const Spacer(),
                    AppButton(
                      label: state is UploadFailed ? 'Загрузить другой' : 'Отмена',
                      variant: AppButtonVariant.ghost,
                      fullWidth: true,
                      onPressed: () async {
                        if (state is UploadFailed) {
                          Navigator.of(context).pop();
                          return;
                        }
                        final ok = await _confirmCancel(context);
                        if (!context.mounted) return;
                        if (ok) {
                          await context.read<UploadCubit>().cancel();
                          if (context.mounted) Navigator.of(context).pop();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SpinnerHero extends StatefulWidget {
  const _SpinnerHero();

  @override
  State<_SpinnerHero> createState() => _SpinnerHeroState();
}

class _SpinnerHeroState extends State<_SpinnerHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
        ..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      decoration: const BoxDecoration(
        color: AppColors.brandPrimarySoft,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: RotationTransition(
          turns: _ctrl,
          child:
              const Icon(LucideIcons.loader2, size: 40, color: AppColors.brandPrimary),
        ),
      ),
    );
  }
}

class _ErrorHero extends StatelessWidget {
  final String message;
  const _ErrorHero({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      decoration: const BoxDecoration(
        color: AppColors.stateErrorSoft,
        shape: BoxShape.circle,
      ),
      child: const Icon(LucideIcons.alertCircle,
          size: 40, color: AppColors.stateError),
    );
  }
}
