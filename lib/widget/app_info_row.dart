import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// A label on the left and a value (text or any widget) on the right.
class AppInfoRow extends StatelessWidget {
  const AppInfoRow({super.key, required this.label, this.value, this.trailing})
    : assert(
        value != null || trailing != null,
        'Provide either a value or a trailing widget.',
      );

  final String label;
  final String? value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = ShadTheme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Text(
            label,
            style: textTheme.small.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child:
                  trailing ??
                  Text(
                    value!,
                    textAlign: TextAlign.end,
                    style: textTheme.muted,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
