import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../ui/buttons/app_button.dart';
import '../../../ui/nav/app_bar_widget.dart';
import '../data/documents_repository.dart';
import 'processing_screen.dart';
import 'widgets/upload_sheet.dart';

class PreviewScreen extends StatefulWidget {
  final PickedDocument picked;
  const PreviewScreen({super.key, required this.picked});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  bool _uploading = false;

  Future<void> _recognize() async {
    setState(() => _uploading = true);
    final repo = context.read<DocumentsRepository>();
    final doc = await repo.upload(
      fileName: widget.picked.name,
      sizeBytes: widget.picked.sizeBytes,
      path: widget.picked.path,
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ProcessingScreen(documentId: doc.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.picked;
    final ext = p.name.contains('.') ? p.name.split('.').last.toUpperCase() : 'FILE';
    final isImage = p.path != null &&
        ['jpg', 'jpeg', 'png'].contains(ext.toLowerCase());

    return Scaffold(
      appBar: const AppBarWidget(title: 'Загрузка', showBack: true),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(p.name, style: AppTypography.headingMd),
              const SizedBox(height: AppSpacing.s1),
              Text(
                '$ext · ${formatBytes(p.sizeBytes)}',
                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.s4),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    borderRadius: AppRadii.lgR,
                    border: Border.all(color: AppColors.borderDefault),
                  ),
                  child: isImage
                      ? ClipRRect(
                          borderRadius: AppRadii.lgR,
                          child: Image.file(File(p.path!), fit: BoxFit.cover),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(LucideIcons.fileText,
                                size: 64, color: AppColors.textTertiary),
                            const SizedBox(height: AppSpacing.s2),
                            Text('Превью документа',
                                style: AppTypography.caption
                                    .copyWith(color: AppColors.textTertiary)),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              AppButton(
                label: 'Распознать документ',
                fullWidth: true,
                loading: _uploading,
                onPressed: _uploading ? null : _recognize,
              ),
              const SizedBox(height: AppSpacing.s2),
              AppButton(
                label: 'Загрузить другой',
                variant: AppButtonVariant.secondary,
                fullWidth: true,
                onPressed: _uploading ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

