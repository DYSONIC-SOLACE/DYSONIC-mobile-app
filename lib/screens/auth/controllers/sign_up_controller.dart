import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/auth_providers.dart';
import 'auth_form_controller.dart';

class SignUpController extends AuthFormController with GoogleSsoMixin {
  Future<bool> signUp({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
  }) => runAction<void>(
    () => ref
        .read(authRepositoryProvider)
        .signUpWithEmail(
          firstName: firstName,
          lastName: lastName,
          username: username,
          email: email,
          password: password,
        ),
  );

  Future<bool> resendVerification(String email) => runAction<void>(
    () =>
        ref.read(authRepositoryProvider).resendVerificationEmail(email: email),
  );

  /// Clears a stale error, e.g. when the user steps back in the flow.
  void clearError() => state = const AuthFormState();
}

final signUpControllerProvider =
    NotifierProvider.autoDispose<SignUpController, AuthFormState>(
      SignUpController.new,
    );
