import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../screens/status/widgets/status_tone.dart';

/// Small rounded label for a state ("Online", "Offline"...).
class AppStatusPill extends StatelessWidget {
  const AppStatusPill(this.text, {super.key, required this.tone});

  final String text;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final color = tone.resolve(theme);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Text(
          text,
          style: theme.textTheme.small.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
