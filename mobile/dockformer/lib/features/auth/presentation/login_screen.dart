import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../ui/buttons/app_button.dart';
import '../../../ui/inputs/app_input.dart';
import '../../../ui/nav/app_bar_widget.dart';
import 'bloc/auth_cubit.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController(text: 'test@test.com');
  final _password = TextEditingController(text: 'test');

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _login(BuildContext context) {
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().login(_email.text.trim(), _password.text);
  }

  void _forgot(BuildContext context) async {
    await context.read<AuthCubit>().forgotPassword(_email.text.trim());
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ссылка отправлена на почту')),
    );
  }

  Future<void> _register(BuildContext context) async {
    final emailCtrl = TextEditingController(text: _email.text.trim());
    final passCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfacePage,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.lgR),
        title: const Text('Регистрация'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppInput(label: 'Email', controller: emailCtrl),
            const SizedBox(height: AppSpacing.s3),
            AppInput(label: 'Пароль', controller: passCtrl, obscure: true),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true), child: const Text('Создать')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context
          .read<AuthCubit>()
          .register(emailCtrl.text.trim(), passCtrl.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppBarWidget(title: 'Вход'),
      body: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (prev, curr) => curr is AuthError,
        listener: (context, state) {
          if (state is AuthError) _showErrorDialog(context, state.message);
        },
        builder: (context, state) {
          final loading = state is AuthLoading;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.s4),
                  Text('Войдите в Doc2Form', style: AppTypography.headingLg),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    'Превратите документы в заполненные формы за пару кликов.',
                    style: AppTypography.bodyMd
                        .copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  AppInput(
                    label: 'Email',
                    controller: _email,
                    placeholder: 'name@example.com',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  AppInput(
                    label: 'Пароль',
                    controller: _password,
                    obscure: true,
                  ),
                  const SizedBox(height: AppSpacing.s5),
                  AppButton(
                    label: 'Войти',
                    fullWidth: true,
                    loading: loading,
                    onPressed: () => _login(context),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  // AppButton(
                  //   label: 'Забыли пароль?',
                  //   variant: AppButtonVariant.ghost,
                  //   size: AppButtonSize.sm,
                  //   fullWidth: true,
                  //   onPressed: () => _forgot(context),
                  // ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Нет аккаунта?',
                        style: AppTypography.bodySm
                            .copyWith(color: AppColors.textSecondary),
                      ),
                      AppButton(
                        label: 'Зарегистрироваться',
                        variant: AppButtonVariant.ghost,
                        size: AppButtonSize.sm,
                        onPressed: () => _register(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

Future<void> _showErrorDialog(BuildContext context, String message) async {
  // Закрываем клавиатуру.
  FocusScope.of(context).unfocus();
  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => Dialog(
      backgroundColor: AppColors.surfacePage,
      shape: RoundedRectangleBorder(borderRadius: AppRadii.lgR),
      insetPadding: const EdgeInsets.all(AppSpacing.s5),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.stateErrorSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(LucideIcons.alertCircle,
                      size: 22, color: AppColors.stateError),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: Text('Не получилось', style: AppTypography.headingMd),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s3),
            Text(
              message,
              style:
                  AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: 'Понятно',
              fullWidth: true,
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      ),
    ),
  );
  if (context.mounted) {
    context.read<AuthCubit>().clearError();
  }
}
