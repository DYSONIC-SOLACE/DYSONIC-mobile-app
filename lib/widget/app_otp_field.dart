import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../theme/app_motion.dart';

/// Which characters the boxes accept.
enum AppCodeType { digits, alphanumeric }

/// Row of single-character boxes backed by one hidden [TextField].
/// The parent owns [controller] (so it can clear it after a wrong code).
class AppOtpField extends StatefulWidget {
  const AppOtpField({
    super.key,
    required this.controller,
    required this.length,
    this.type = AppCodeType.digits,
    this.focusNode,
    this.onCompleted,
    this.hasError = false,
    this.enabled = true,
    this.autofocus = true,
  });

  final TextEditingController controller;
  final int length;
  final AppCodeType type;
  final FocusNode? focusNode;

  /// Called once each time the last character is entered.
  final ValueChanged<String>? onCompleted;
  final bool hasError;
  final bool enabled;
  final bool autofocus;

  @override
  State<AppOtpField> createState() => _AppOtpFieldState();
}

class _AppOtpFieldState extends State<AppOtpField> {
  static const _gap = 8.0;

  FocusNode? _ownedFocus;
  String _lastCompleted = '';

  FocusNode get _focus => widget.focusNode ?? (_ownedFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(AppOtpField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChanged);
      widget.controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _ownedFocus?.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final text = widget.controller.text;
    if (text.length < widget.length) {
      _lastCompleted = '';
    } else if (text != _lastCompleted) {
      _lastCompleted = text;
      widget.onCompleted?.call(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDigits = widget.type == AppCodeType.digits;

    return Semantics(
      label: isDigits
          ? 'Verification code, ${widget.length} digits'
          : 'Device code, ${widget.length} characters',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.enabled ? _focus.requestFocus : null,
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                alwaysIncludeSemantics: true,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  autofocus: widget.autofocus,
                  enabled: widget.enabled,
                  keyboardType: isDigits
                      ? TextInputType.number
                      : TextInputType.visiblePassword,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  autocorrect: false,
                  enableSuggestions: false,
                  autofillHints: isDigits
                      ? const [AutofillHints.oneTimeCode]
                      : null,
                  showCursor: false,
                  enableInteractiveSelection: false,
                  inputFormatters: [
                    if (isDigits)
                      FilteringTextInputFormatter.digitsOnly
                    else ...[
                      FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                      _UpperCaseFormatter(),
                    ],
                    LengthLimitingTextInputFormatter(widget.length),
                  ],
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    counterText: '',
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ),
            ExcludeSemantics(
              child: IgnorePointer(
                child: ListenableBuilder(
                  listenable: Listenable.merge([widget.controller, _focus]),
                  builder: (context, _) {
                    final text = widget.controller.text;
                    final focused = _focus.hasFocus && widget.enabled;
                    final activeIndex = text.length.clamp(0, widget.length - 1);
                    return Row(
                      children: [
                        for (var i = 0; i < widget.length; i++) ...[
                          if (i > 0) const SizedBox(width: _gap),
                          Expanded(
                            child: _OtpBox(
                              character: i < text.length ? text[i] : '',
                              isActive: focused && i == activeIndex,
                              hasError: widget.hasError,
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({
    required this.character,
    required this.isActive,
    required this.hasError,
  });

  final String character;
  final bool isActive;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;

    final borderColor = hasError
        ? colors.destructive
        : isActive
        ? colors.ring
        : colors.border;

    return AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.emphasized,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: theme.radius,
        border: Border.all(
          color: borderColor,
          width: isActive || hasError ? 2 : 1,
        ),
      ),
      child: Text(character, style: theme.textTheme.h4),
    );
  }
}

class _UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
