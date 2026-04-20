import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

class AppInput extends StatefulWidget {
  final String? label;
  final String? placeholder;
  final String? helper;
  final String? errorText;
  final TextEditingController? controller;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final bool obscure;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int? maxLines;
  final FocusNode? focusNode;
  final VoidCallback? onSubmitted;

  const AppInput({
    super.key,
    this.label,
    this.placeholder,
    this.helper,
    this.errorText,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.obscure = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.focusNode,
    this.onSubmitted,
  });

  @override
  State<AppInput> createState() => _AppInputState();
}

class _AppInputState extends State<AppInput> {
  late final FocusNode _focusNode;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocus);
  }

  void _onFocus() {
    setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocus);
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isError = widget.errorText != null;
    final disabled = !widget.enabled;

    Color borderColor;
    double borderWidth;
    Color fillColor = AppColors.surfacePage;
    if (disabled) {
      borderColor = AppColors.borderDefault;
      borderWidth = 1;
      fillColor = AppColors.surfaceSubtle;
    } else if (isError) {
      borderColor = AppColors.stateError;
      borderWidth = 2;
    } else if (_focused) {
      borderColor = AppColors.brandPrimary;
      borderWidth = 2;
    } else {
      borderColor = AppColors.borderDefault;
      borderWidth = 1;
    }

    final helperText = isError ? widget.errorText : widget.helper;
    final helperColor = isError ? AppColors.stateError : AppColors.textSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!, style: AppTypography.labelMd.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: AppSpacing.s1),
        ],
        Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4, vertical: AppSpacing.s3),
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: AppRadii.mdR,
            border: Border.all(color: borderColor, width: borderWidth),
          ),
          child: TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            enabled: widget.enabled,
            obscureText: widget.obscure,
            onChanged: widget.onChanged,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            maxLines: widget.obscure ? 1 : widget.maxLines,
            onSubmitted: widget.onSubmitted == null ? null : (_) => widget.onSubmitted!(),
            style: AppTypography.bodyMd.copyWith(
              color: disabled ? AppColors.textTertiary : AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: widget.placeholder,
              hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textTertiary),
              border: InputBorder.none,
              isCollapsed: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: AppSpacing.s1),
          Text(helperText, style: AppTypography.caption.copyWith(color: helperColor)),
        ],
      ],
    );
  }
}
