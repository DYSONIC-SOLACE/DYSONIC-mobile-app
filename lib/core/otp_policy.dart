abstract final class OtpPolicy {
  static const int length = 6;
  static const Duration validity = Duration(minutes: 1);
  static const Duration resendCooldown = Duration(seconds: 15);
}
