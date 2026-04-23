import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../ui/cards/document_card.dart';
import '../../../ui/misc/empty_state.dart';
import '../../../ui/misc/inline_error.dart';
import '../../../ui/misc/skeleton.dart';
import '../../../ui/nav/app_bar_widget.dart';
import '../domain/document.dart';
import 'bloc/documents_list_cubit.dart';
import 'document_detail_screen.dart';
import 'preview_screen.dart';
import 'widgets/upload_sheet.dart';

class DocumentsListScreen extends StatelessWidget {
  const DocumentsListScreen({super.key});

  Future<void> _onUpload(BuildContext context) async {
    final picked = await showUploadSheet(context);
    if (picked == null || !context.mounted) return;
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(builder: (_) => PreviewScreen(picked: picked)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppBarWidget(title: 'Документы'),
      body: SafeArea(
        child: BlocBuilder<DocumentsListCubit, DocumentsListState>(
          builder: (context, state) {
            return _Body(state: state, onUpload: () => _onUpload(context));
          },
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final DocumentsListState state;
  final VoidCallback onUpload;
  const _Body({required this.state, required this.onUpload});

  @override
  Widget build(BuildContext context) {
    if (state.loading) {
      return ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.s4),
        itemCount: 5,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.s3),
        itemBuilder: (_, __) => const Skeleton(height: 88),
      );
    }
    if (state.error != null) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: InlineError(
          message: state.error!,
          onRetry: () => context.read<DocumentsListCubit>().refresh(),
        ),
      );
    }
    final items = state.items;
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: EmptyState(
          icon: LucideIcons.files,
          title: 'Здесь пока пусто',
          description: 'Загрузите свой первый документ.',
          ctaLabel: 'Загрузить документ',
          onCta: onUpload,
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.s4),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.s3),
      itemBuilder: (_, i) {
        final d = items[i];
        return DocumentCard(
          title: d.name,
          meta: formatDocumentMeta(
              fieldsCount: d.fields.length, createdAt: d.createdAt),
          tone: d.status.tone,
          badgeLabel: d.status == DocumentStatus.success ? 'Готово' : 'В работе',
          onTap: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(builder: (_) => DocumentDetailScreen(documentId: d.id)),
          ),
        );
      },
    );
  }
}
