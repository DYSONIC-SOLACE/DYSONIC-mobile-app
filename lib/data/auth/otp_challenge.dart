import 'package:flutter/foundation.dart';

import '../../core/otp_policy.dart';

/// Timing of an issued one-time code. Deadlines are absolute, so the
/// countdowns stay correct even if the app is backgrounded.
@immutable
class OtpChallenge {
  const OtpChallenge({
    required this.issuedAt,
    this.validFor = OtpPolicy.validity,
    this.resendAfter = OtpPolicy.resendCooldown,
  });

  /// Starts the clocks now. The backend may override the defaults.
  factory OtpChallenge.issuedNow({Duration? validFor, Duration? resendAfter}) =>
      OtpChallenge(
        issuedAt: DateTime.now(),
        validFor: validFor ?? OtpPolicy.validity,
        resendAfter: resendAfter ?? OtpPolicy.resendCooldown,
      );

  /// Reads optional `expiresInSeconds` / `resendInSeconds` from the response.
  factory OtpChallenge.fromJson(Map<String, dynamic>? json) =>
      OtpChallenge.issuedNow(
        validFor: _seconds(json?['expiresInSeconds']),
        resendAfter: _seconds(json?['resendInSeconds']),
      );

  final DateTime issuedAt;
  final Duration validFor;
  final Duration resendAfter;

  DateTime get expiresAt => issuedAt.add(validFor);
  DateTime get resendAt => issuedAt.add(resendAfter);

  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);
  Duration remainingValidity(DateTime now) => _until(expiresAt, now);
  Duration remainingCooldown(DateTime now) => _until(resendAt, now);

  static Duration _until(DateTime target, DateTime now) {
    final remaining = target.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  static Duration? _seconds(Object? value) =>
      value is int ? Duration(seconds: value) : null;
}
