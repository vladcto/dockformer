import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../ui/sheets/app_bottom_sheet.dart';

class PickedDocument {
  final String name;
  final int sizeBytes;
  final String? path;
  const PickedDocument({required this.name, required this.sizeBytes, this.path});
}

enum _UploadSource { camera, gallery, files }

/// Открывает sheet, возвращает PickedDocument. Picker запускается уже после
/// закрытия sheet — иначе при перезапуске Activity (камера, low-memory)
/// контекст sheet'а уничтожается и происходят странные баги.
Future<PickedDocument?> showUploadSheet(BuildContext context) async {
  final source = await showAppBottomSheet<_UploadSource>(
    context: context,
    title: 'Загрузить документ',
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Action(
          icon: LucideIcons.camera,
          label: 'Камера',
          onTap: () => Navigator.pop(ctx, _UploadSource.camera),
        ),
        _Action(
          icon: LucideIcons.image,
          label: 'Галерея',
          onTap: () => Navigator.pop(ctx, _UploadSource.gallery),
        ),
        _Action(
          icon: LucideIcons.folder,
          label: 'Файлы',
          onTap: () => Navigator.pop(ctx, _UploadSource.files),
        ),
      ],
    ),
  );
  if (source == null || !context.mounted) return null;

  try {
    switch (source) {
      case _UploadSource.camera:
        return await _pickImage(context, ImageSource.camera);
      case _UploadSource.gallery:
        return await _pickImage(context, ImageSource.gallery);
      case _UploadSource.files:
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
        );
        final f = result?.files.single;
        if (f == null) return null;
        return PickedDocument(name: f.name, sizeBytes: f.size, path: f.path);
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Не удалось получить файл: $e')));
    }
    return null;
  }
}

Future<PickedDocument?> _pickImage(BuildContext context, ImageSource src) async {
  final picker = ImagePicker();
  final x = await picker.pickImage(
    source: src,
    imageQuality: 85,
    requestFullMetadata: false,
  );
  if (x == null) return null;
  final size = await File(x.path).length();
  return PickedDocument(name: _basename(x.path), sizeBytes: size, path: x.path);
}

/// Восстанавливает файл, если Activity была уничтожена камерой (low memory).
/// Вызывается на старте приложения.
Future<PickedDocument?> recoverLostImage() async {
  try {
    final lost = await ImagePicker().retrieveLostData();
    if (lost.isEmpty || lost.file == null) return null;
    final f = lost.file!;
    final size = await File(f.path).length();
    return PickedDocument(name: _basename(f.path), sizeBytes: size, path: f.path);
  } catch (_) {
    return null;
  }
}

String _basename(String path) {
  final i = path.lastIndexOf('/');
  return i == -1 ? path : path.substring(i + 1);
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _Action({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: AppRadii.mdR,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.mdR,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s3),
          child: Row(
            children: [
              Icon(icon, size: 24, color: AppColors.textPrimary),
              const SizedBox(width: AppSpacing.s3),
              Text(label, style: AppTypography.bodyMd),
            ],
          ),
        ),
      ),
    );
  }
}
