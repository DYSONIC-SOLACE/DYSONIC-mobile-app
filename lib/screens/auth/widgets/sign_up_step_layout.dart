import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/failure.dart';
import '../../../widget/app_button.dart';
import 'auth_error_alert.dart';

/// Shared frame for every step: heading, description, content, Continue.
class SignUpStepLayout extends StatelessWidget {
  const SignUpStepLayout({
    super.key,
    required this.title,
    required this.description,
    required this.child,
    required this.onContinue,
    this.isLoading = false,
    this.failure,
  });

  final String title;
  final String description;
  final Widget child;
  final VoidCallback onContinue;
  final bool isLoading;
  final Failure? failure;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.h4),
        const SizedBox(height: 4),
        Text(description, style: theme.textTheme.muted),
        const SizedBox(height: 24),
        if (failure != null) ...[
          AuthErrorAlert(failure: failure!),
          const SizedBox(height: 16),
        ],
        child,
        const SizedBox(height: 24),
        AppButton(
          label: 'Continue',
          isLoading: isLoading,
          onPressed: onContinue,
        ),
      ],
    );
  }
}
