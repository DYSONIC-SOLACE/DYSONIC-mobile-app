import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../theme/app_brand.dart';
import '../../../core/app_links.dart';
import '../../../core/util/validators.dart';
import 'package:go_router/go_router.dart';
import '../../../router/app_routes.dart';
import '../../../widget/app_text_field.dart';
import '../controllers/sign_up_controller.dart';
import '../controllers/sign_up_flow_controller.dart';
import '../widgets/sign_up_step_layout.dart';

class UsernameStep extends ConsumerStatefulWidget {
  const UsernameStep({super.key});

  @override
  ConsumerState<UsernameStep> createState() => _UsernameStepState();
}

class _UsernameStepState extends ConsumerState<UsernameStep> {
  final _formKey = GlobalKey<ShadFormState>();
  late final TapGestureRecognizer _termsTap;
  late final TapGestureRecognizer _privacyTap;

  bool _accepted = false;
  String? _termsError;

  @override
  void initState() {
    super.initState();
    _termsTap = TapGestureRecognizer()
      ..onTap = () => context.push(AppRoutes.terms);
    _privacyTap = TapGestureRecognizer()
      ..onTap = () => context.push(AppRoutes.privacy);
  }

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final form = _formKey.currentState!;
    final formValid = form.saveAndValidate();
    setState(
      () => _termsError = _accepted ? null : 'You must accept to continue',
    );
    if (!formValid || !_accepted) return;

    final flow = ref.read(signUpFlowProvider.notifier);
    flow.saveUsername((form.value['username'] as String).trim());

    final draft = ref.read(signUpFlowProvider);
    final ok = await ref
        .read(signUpControllerProvider.notifier)
        .signUp(
          name: draft.fullName,
          email: draft.email,
          password: draft.password,
          username: draft.username,
        );
    if (ok && mounted) flow.markSubmitted();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final draft = ref.watch(signUpFlowProvider);
    final state = ref.watch(signUpControllerProvider);
    final busy = state.isLoading;

    final bodyStyle = theme.textTheme.small.copyWith(
      fontWeight: FontWeight.w400,
      height: 1.5,
    );
    final linkStyle = bodyStyle.copyWith(
      color: theme.linkButtonTheme.foregroundColor ?? colors.primary,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
    );

    return SignUpStepLayout(
      title: 'Create username',
      description: 'Choose a username to get started.',
      isLoading: busy,
      failure: state.failure,
      onContinue: _submit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShadForm(
            key: _formKey,
            child: AppTextField(
              id: 'username',
              label: 'Username',
              placeholder: 'Choose a username',
              initialValue: draft.username,
              textInputAction: TextInputAction.done,
              validator: Validators.username,
              enabled: !busy,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: ShadCheckbox(
                  value: _accepted,
                  enabled: !busy,
                  decoration: ShadDecoration(
                    border: ShadBorder.all(
                      color: AppBrand.goldBorder,
                      width: 1.5,
                      radius: BorderRadius.circular(6),
                    ),
                  ),
                  onChanged: (v) => setState(() {
                    _accepted = v;
                    _termsError = null;
                  }),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: bodyStyle,
                    children: [
                      const TextSpan(text: 'I agree with the '),
                      TextSpan(
                        text: 'Terms and Conditions',
                        style: linkStyle,
                        recognizer: _termsTap,
                      ),
                      const TextSpan(text: ' and '),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: linkStyle,
                        recognizer: _privacyTap,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (_termsError != null) ...[
            const SizedBox(height: 8),
            Text(
              _termsError!,
              style: theme.textTheme.small.copyWith(color: colors.destructive),
            ),
          ],
        ],
      ),
    );
  }
}
