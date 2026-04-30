import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../ui/buttons/app_button.dart';
import '../../../ui/cards/action_card.dart';
import '../../../ui/cards/document_card.dart';
import '../../../ui/misc/empty_state.dart';
import '../../../ui/misc/inline_error.dart';
import '../../../ui/misc/skeleton.dart';
import '../../../ui/nav/app_bar_widget.dart';
import '../../documents/domain/document.dart';
import '../../documents/presentation/bloc/documents_list_cubit.dart';
import '../../documents/presentation/document_detail_screen.dart';
import '../../documents/presentation/preview_screen.dart';
import '../../documents/presentation/widgets/upload_sheet.dart';
import '../../form_fill/presentation/form_upload_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _onUpload(BuildContext context) async {
    final picked = await showUploadSheet(context);
    if (picked == null || !context.mounted) return;
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(builder: (_) => PreviewScreen(picked: picked)),
    );
  }

  void _onForm(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(builder: (_) => const FormUploadScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppBarWidget(title: 'Doc2Form'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ActionCard(
                icon: LucideIcons.upload,
                iconColor: AppColors.brandPrimary,
                iconBg: AppColors.brandPrimarySoft,
                title: 'Загрузить документ',
                subtitle: 'Сфотографируйте или выберите файл',
                ctaLabel: 'Загрузить',
                ctaVariant: AppButtonVariant.primary,
                onPressed: () => _onUpload(context),
              ),
              const SizedBox(height: AppSpacing.s4),
              ActionCard(
                icon: LucideIcons.fileEdit,
                iconColor: AppColors.stateWarning,
                iconBg: AppColors.stateWarningSoft,
                title: 'Заполнить форму',
                subtitle: 'Подставим значения в .docx-шаблон',
                ctaLabel: 'Заполнить',
                ctaVariant: AppButtonVariant.secondary,
                onPressed: () => _onForm(context),
              ),
              const SizedBox(height: AppSpacing.s6),
              Text('Последние документы', style: AppTypography.headingMd),
              const SizedBox(height: AppSpacing.s4),
              BlocBuilder<DocumentsListCubit, DocumentsListState>(
                builder: (context, state) {
                  if (state.loading) {
                    return Column(
                      children: List.generate(
                          3,
                          (_) => const Padding(
                                padding: EdgeInsets.only(bottom: AppSpacing.s3),
                                child: Skeleton(height: 88),
                              )),
                    );
                  }
                  if (state.error != null) {
                    return InlineError(
                      message: state.error!,
                      onRetry: () => context.read<DocumentsListCubit>().refresh(),
                    );
                  }
                  if (state.items.isEmpty) {
                    return EmptyState(
                      icon: LucideIcons.fileText,
                      title: 'Загрузите первый документ',
                      ctaLabel: 'Загрузить',
                      onCta: () => _onUpload(context),
                    );
                  }
                  final items = [...state.items]
                    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
                  final last3 = items.take(3).toList();
                  return Column(
                    children: [
                      for (final d in last3)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.s3),
                          child: DocumentCard(
                            title: d.name,
                            meta: formatDocumentMeta(
                                fieldsCount: d.fields.length, createdAt: d.createdAt),
                            tone: d.status.tone,
                            badgeLabel: d.status == DocumentStatus.success
                                ? 'Готово'
                                : 'В работе',
                            onTap: () => Navigator.of(context, rootNavigator: true).push(
                              MaterialPageRoute(
                                builder: (_) => DocumentDetailScreen(documentId: d.id),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

