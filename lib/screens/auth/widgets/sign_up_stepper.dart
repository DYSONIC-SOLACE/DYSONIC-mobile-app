import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../theme/app_motion.dart';
import '../controllers/sign_up_flow_controller.dart';

class SignUpStepper extends StatelessWidget {
  const SignUpStepper({super.key, required this.current});

  final SignUpStep current;

  static const _dotSize = 32.0;
  static const Map<SignUpStep, IconData> _icons = {
    SignUpStep.name: LucideIcons.user,
    SignUpStep.email: LucideIcons.mail,
    SignUpStep.password: LucideIcons.lock,
    SignUpStep.username: LucideIcons.atSign,
  };

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final step in SignUpStep.values) ...[
          _StepDot(
            label: step.label,
            icon: _icons[step]!,
            isActive: step.index <= current.index,
          ),
          if (!step.isLast)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: _dotSize / 2 - 1),
                child: AnimatedContainer(
                  duration: AppMotion.medium,
                  height: 2,
                  color: step.index < current.index
                      ? colors.primary
                      : colors.border,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.label,
    required this.icon,
    required this.isActive,
  });

  final String label;
  final IconData icon;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: AppMotion.medium,
          width: SignUpStepper._dotSize,
          height: SignUpStepper._dotSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? colors.primary : colors.muted,
          ),
          child: Icon(
            icon,
            size: 16,
            color: isActive ? colors.primaryForeground : colors.mutedForeground,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.small.copyWith(
            fontSize: 10,
            color: isActive ? colors.foreground : colors.mutedForeground,
          ),
        ),
      ],
    );
  }
}
