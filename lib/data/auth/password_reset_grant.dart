import 'package:flutter/foundation.dart';

/// Proof that the emailed code was correct. Pass [token] to
/// `AuthRepository.resetPassword`.
@immutable
class PasswordResetGrant {
  const PasswordResetGrant(this.token);

  final String token;
}
