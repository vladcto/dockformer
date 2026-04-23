import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../app/config.dart';
import '../../../app/di.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../ui/badges/app_badge.dart';
import '../../../ui/buttons/app_button.dart';
import '../../../ui/misc/inline_error.dart';
import '../../../ui/misc/skeleton.dart';
import '../../../ui/nav/app_bar_widget.dart';
import '../data/documents_repository.dart';
import '../domain/document.dart';
import 'bloc/document_detail_cubit.dart';
import 'result_fields_screen.dart';
import 'widgets/confirm_delete_sheet.dart';

class DocumentDetailScreen extends StatelessWidget {
  final String documentId;
  const DocumentDetailScreen({super.key, required this.documentId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          DocumentDetailCubit(ctx.read<DocumentsRepository>())..load(documentId),
      child: const _View(),
    );
  }
}

class _View extends StatelessWidget {
  const _View();

  Future<void> _delete(BuildContext context, Document doc) async {
    final ok = await showConfirmDeleteSheet(context, name: doc.name);
    if (!ok || !context.mounted) return;
    final deleted = await context.read<DocumentDetailCubit>().delete();
    if (!context.mounted) return;
    if (deleted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Документ удалён')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DocumentDetailCubit, DocumentDetailState>(
      builder: (context, state) {
        final doc = state.document;
        return Scaffold(
          appBar: AppBarWidget(
            title: doc?.name ?? '',
            showBack: true,
            trailing: doc == null
                ? null
                : IconButton(
                    icon: const Icon(LucideIcons.trash, color: AppColors.stateError),
                    onPressed: () => _delete(context, doc),
                  ),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: state.loading
                  ? const Skeleton(height: 400)
                  : state.error != null
                      ? InlineError(
                          message: state.error!,
                          onRetry: () => context
                              .read<DocumentDetailCubit>()
                              .load(doc?.id ?? ''),
                        )
                      : doc == null
                          ? const SizedBox.shrink()
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _DocumentPreview(document: doc),
                                const SizedBox(height: AppSpacing.s4),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${doc.fields.length} полей распознано',
                                            style: AppTypography.titleMd,
                                          ),
                                          const SizedBox(height: AppSpacing.s1),
                                          Text(
                                            formatUploadedAt(doc.createdAt),
                                            style: AppTypography.bodySm.copyWith(
                                                color: AppColors.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ),
                                    AppBadge(
                                      tone: doc.status.tone,
                                      label: doc.status == DocumentStatus.success
                                          ? 'Готово'
                                          : 'В работе',
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.s5),
                                Text('Поля документа',
                                    style: AppTypography.headingMd),
                                const SizedBox(height: AppSpacing.s3),
                                Expanded(
                                  child: ListView(
                                    children: [
                                      for (final f in doc.fields.take(4))
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              bottom: AppSpacing.s2),
                                          child: _FieldRow(
                                              labelText: f.key, value: f.value),
                                        ),
                                      if (doc.fields.length > 4)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              top: AppSpacing.s1),
                                          child: Text(
                                            'и ещё ${doc.fields.length - 4} полей',
                                            style: AppTypography.caption.copyWith(
                                                color: AppColors.textBrand),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                AppButton(
                                  label: 'Редактировать поля',
                                  fullWidth: true,
                                  onPressed: () =>
                                      Navigator.of(context).push(MaterialPageRoute(
                                    builder: (_) =>
                                        ResultFieldsScreen(document: doc),
                                  )),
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

class _DocumentPreview extends StatelessWidget {
  final Document document;
  const _DocumentPreview({required this.document});

  bool get _isImage {
    final n = document.name.toLowerCase();
    return n.endsWith('.jpg') || n.endsWith('.jpeg') || n.endsWith('.png');
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      height: 200,
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: AppRadii.lgR,
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: const Center(
        child: Icon(LucideIcons.fileText,
            size: 48, color: AppColors.textTertiary),
      ),
    );

    if (!document.hasFile || !_isImage) return placeholder;

    final token = sl<AuthTokenHolder>().token;
    final url = '${AppConfig.apiBaseUrl}/documents/${document.id}/file';
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: AppRadii.lgR,
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: ClipRRect(
        borderRadius: AppRadii.lgR,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          width: double.infinity,
          headers: token != null ? {'Authorization': 'Bearer $token'} : null,
          errorBuilder: (_, __, ___) => placeholder,
        ),
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  final String labelText;
  final String value;
  const _FieldRow({required this.labelText, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.surfacePage,
        borderRadius: AppRadii.mdR,
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(labelText,
              style:
                  AppTypography.caption.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text(value, style: AppTypography.bodyMd),
        ],
      ),
    );
  }
}
