import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../ui/buttons/app_button.dart';
import '../../../../ui/inputs/app_input.dart';
import '../../../../ui/sheets/app_bottom_sheet.dart';
import '../../domain/field.dart';

enum FieldSheetAction { save, delete }

class FieldSheetResult {
  final FieldSheetAction action;
  final DocField? field;
  const FieldSheetResult(this.action, [this.field]);
}

Future<FieldSheetResult?> showEditFieldSheet(
  BuildContext context, {
  DocField? initial,
}) {
  final keyCtrl = TextEditingController(text: initial?.key ?? '');
  final valueCtrl = TextEditingController(text: initial?.value ?? '');

  return showAppBottomSheet<FieldSheetResult>(
    context: context,
    title: initial == null ? 'Добавить поле' : 'Изменить поле',
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final canSave =
            keyCtrl.text.trim().isNotEmpty && valueCtrl.text.trim().isNotEmpty;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppInput(
              label: 'Название поля',
              controller: keyCtrl,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.s4),
            AppInput(
              label: 'Значение',
              controller: valueCtrl,
              onChanged: (_) => setState(() {}),
              errorText: valueCtrl.text.trim().isEmpty && initial != null
                  ? 'Поле не должно быть пустым'
                  : null,
            ),
            const SizedBox(height: AppSpacing.s4),
            Row(
              children: [
                if (initial != null)
                  Expanded(
                    child: AppButton(
                      label: 'Удалить поле',
                      variant: AppButtonVariant.ghost,
                      danger: true,
                      onPressed: () => Navigator.pop(
                          ctx, const FieldSheetResult(FieldSheetAction.delete)),
                    ),
                  ),
                if (initial != null) const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: AppButton(
                    label: 'Сохранить',
                    onPressed: canSave
                        ? () => Navigator.pop(
                              ctx,
                              FieldSheetResult(
                                FieldSheetAction.save,
                                DocField(
                                    key: keyCtrl.text.trim(),
                                    value: valueCtrl.text.trim()),
                              ),
                            )
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s2),
          ],
        );
      },
    ),
  );
}
