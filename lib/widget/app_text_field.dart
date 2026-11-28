import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Must be used inside a [ShadForm]; [id] is the key in the form's values.
/// When [label] is null the field shows only its placeholder.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.id,
    this.label,
    this.placeholder,
    this.initialValue,
    this.validator,
    this.onChanged,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.leading,
    this.trailing,
    this.enabled = true,
  });

  final String id;
  final String? label;
  final String? placeholder;
  final String? initialValue;
  final String? Function(String value)? validator;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final Widget? leading;
  final Widget? trailing;
  final bool enabled;

  static const _labelHeight = 20.0;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      // Room for the label that sits half outside the field.
      padding: EdgeInsets.only(top: label == null ? 0 : _labelHeight / 2),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ShadInputFormField(
            id: id,
            placeholder: placeholder == null ? null : Text(placeholder!),
            initialValue: initialValue,
            validator: validator,
            onChanged: onChanged,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            obscureText: obscureText,
            leading: leading,
            trailing: trailing,
            enabled: enabled,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          if (label case final text?)
            Positioned(
              top: -_labelHeight / 2,
              left: 14,
              child: IgnorePointer(
                child: Container(
                  height: _labelHeight,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.center,
                  // Must match the screen background to "cut" the border.
                  color: colors.background,
                  child: Text(
                    text,
                    style: theme.textTheme.small.copyWith(
                      color: colors.mutedForeground,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
