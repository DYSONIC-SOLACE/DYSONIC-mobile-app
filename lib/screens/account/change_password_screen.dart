import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/util/validators.dart';
import '../../router/app_routes.dart';
import '../../widget/app_button.dart';
import '../../widget/app_password_field.dart';
import '../../widget/soft_gradient_background.dart';
import '../../widget/staggered_entrance.dart';
import '../auth/widgets/auth_error_alert.dart';
import '../settings/widgets/settings_surface.dart';
import 'controllers/account_controllers.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<ShadFormState>();
  String _newPassword = '';

  void _back() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.settings);

  Future<void> _submit() async {
    final form = _formKey.currentState!;
    if (!form.saveAndValidate()) return;

    final ok = await ref
        .read(changePasswordControllerProvider.notifier)
        .submit(
          currentPassword: form.value['currentPassword'] as String,
          newPassword: form.value['newPassword'] as String,
        );
    if (!ok || !mounted) return;

    await _showSuccessDialog();
    if (mounted) _back();
  }

  Future<void> _showSuccessDialog() {
    return showShadDialog<void>(
      context: context,
      builder: (dialogContext) => ShadDialog.alert(
        title: const Text('Password updated'),
        description: const Text(
          'Your password has been changed. You stay signed in on this '
          'device, and other devices were signed out.',
        ),
        actions: [
          AppButton(
            label: 'Done',
            expand: false,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(changePasswordControllerProvider);
    final theme = ShadTheme.of(context);
    final busy = state.isLoading;
    const entranceOffset = Offset(0, 16);

    return SoftGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          centerTitle: true,
          title: Text('Change password', style: theme.textTheme.h4),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(LucideIcons.chevronLeft),
            onPressed: _back,
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: ShadForm(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      StaggeredEntrance(
                        index: 0,
                        offset: entranceOffset,
                        child: Text(
                          'You will stay signed in on this device. '
                          'Other devices will be signed out.',
                          style: theme.textTheme.muted,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (state.failure != null) ...[
                        AuthErrorAlert(failure: state.failure!),
                        const SizedBox(height: 16),
                      ],
                      StaggeredEntrance(
                        index: 1,
                        offset: entranceOffset,
                        child: SettingsSurface(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AppPasswordField(
                                  id: 'currentPassword',
                                  label: 'Current password',
                                  placeholder: 'Enter your current password',
                                  textInputAction: TextInputAction.next,
                                  validator: (v) =>
                                      Validators.required(v, 'Current password'),
                                  enabled: !busy,
                                ),
                                const SizedBox(height: 16),
                                AppPasswordField(
                                  id: 'newPassword',
                                  label: 'New password',
                                  placeholder: 'At least 8 characters',
                                  textInputAction: TextInputAction.next,
                                  validator: Validators.password,
                                  onChanged: (v) => _newPassword = v,
                                  enabled: !busy,
                                ),
                                const SizedBox(height: 16),
                                AppPasswordField(
                                  id: 'confirmPassword',
                                  label: 'Confirm new password',
                                  placeholder: 'Re-enter your new password',
                                  textInputAction: TextInputAction.done,
                                  validator: Validators.confirmPassword(
                                    () => _newPassword,
                                  ),
                                  enabled: !busy,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      StaggeredEntrance(
                        index: 2,
                        offset: entranceOffset,
                        child: AppButton(
                          label: 'Update password',
                          isLoading: busy,
                          onPressed: _submit,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}