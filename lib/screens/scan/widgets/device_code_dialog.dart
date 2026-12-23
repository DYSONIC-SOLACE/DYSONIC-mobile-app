import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/device_code_policy.dart';
import '../../../widget/app_button.dart';
import '../../../widget/app_otp_field.dart';

/// Asks for the device ID. Returns it, or null if the person cancelled.
Future<String?> showDeviceCodeDialog(BuildContext context) {
  return showShadDialog<String>(
    context: context,
    builder: (_) => const DeviceCodeDialog(),
  );
}

class DeviceCodeDialog extends StatefulWidget {
  const DeviceCodeDialog({super.key});

  @override
  State<DeviceCodeDialog> createState() => _DeviceCodeDialogState();
}

class _DeviceCodeDialogState extends State<DeviceCodeDialog> {
  final _code = TextEditingController();

  bool get _isComplete => _code.text.length == DeviceCodePolicy.length;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _submit() {
    if (_isComplete) Navigator.of(context).pop(_code.text);
  }

  @override
  Widget build(BuildContext context) {
    return ShadDialog(
      title: const Text('Enter device code'),
      description: const Text(
        'Type the ${DeviceCodePolicy.length}-character ID of your device.',
      ),
      actions: [
        AppButton(
          label: 'Cancel',
          variant: AppButtonVariant.secondary,
          expand: false,
          onPressed: () => Navigator.of(context).pop(),
        ),
        ValueListenableBuilder(
          valueListenable: _code,
          builder: (_, _, _) => AppButton(
            label: 'Connect',
            expand: false,
            onPressed: _isComplete ? _submit : null,
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: AppOtpField(
          controller: _code,
          length: DeviceCodePolicy.length,
          type: AppCodeType.alphanumeric,
        ),
      ),
    );
  }
}
