import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/util/validators.dart';
import '../../router/app_routes.dart';
import '../../widget/app_button.dart';
import '../../widget/app_password_field.dart';
import 'controllers/reset_password_controller.dart';
import 'widgets/auth_card.dart';
import 'widgets/auth_error_alert.dart';
import 'widgets/auth_layout.dart';
import 'widgets/password_updated_dialog.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, this.token});

  /// From the emailed link: /reset-password?token=...
  final String? token;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<ShadFormState>();
  String _password = '';

  bool get _hasToken => widget.token != null && widget.token!.isNotEmpty;

  Future<void> _submit() async {
    final form = _formKey.currentState!;
    if (!form.saveAndValidate()) return;

    final ok = await ref
        .read(resetPasswordControllerProvider.notifier)
        .resetPassword(
          token: widget.token!,
          newPassword: form.value['password'] as String,
        );
    if (!ok || !mounted) return;

    await showPasswordUpdatedDialog(context);
    if (mounted) context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(resetPasswordControllerProvider);
    final busy = state.isLoading;

    if (!_hasToken) {
      return AuthLayout(
        child: AuthCard(
          title: 'Link not valid',
          description: 'This reset link is missing or has expired.',
          child: AppButton(
            label: 'Request a new link',
            onPressed: () => context.go(AppRoutes.forgotPassword),
          ),
        ),
      );
    }

    return AuthLayout(
      child: AuthCard(
        title: 'Create new password',
        description:
            'Use at least 8 characters with an uppercase letter, a lowercase '
            'letter, a number and a special character.',
        child: ShadForm(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.failure != null) ...[
                AuthErrorAlert(failure: state.failure!),
                const SizedBox(height: 16),
              ],
              AppPasswordField(
                placeholder: 'Enter your password',
                textInputAction: TextInputAction.next,
                validator: Validators.newPassword,
                onChanged: (v) => _password = v,
                enabled: !busy,
              ),
              const SizedBox(height: 16),
              AppPasswordField(
                id: 'confirmPassword',
                label: 'Confirm password',
                placeholder: 'Enter your password',
                textInputAction: TextInputAction.done,
                validator: Validators.confirmPassword(() => _password),
                enabled: !busy,
              ),
              const SizedBox(height: 24),
              AppButton(label: 'Verify', isLoading: busy, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
