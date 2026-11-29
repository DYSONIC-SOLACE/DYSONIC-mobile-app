import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/auth_providers.dart';
import 'auth_form_controller.dart';

class ResetPasswordController extends AuthFormController {
  Future<bool> resetPassword({
    required String token,
    required String newPassword,
  }) => runAction<void>(
    () => ref
        .read(authRepositoryProvider)
        .resetPassword(token: token, newPassword: newPassword),
  );
}

final resetPasswordControllerProvider =
    NotifierProvider.autoDispose<ResetPasswordController, AuthFormState>(
      ResetPasswordController.new,
    );
