import 'package:flutter/foundation.dart';

import '../../core/failure.dart';

enum EnergyState {
  charging('charging', 'Charging'),
  discharging('discharging', 'On battery'),
  idle('idle', 'Idle');

  const EnergyState(this.apiValue, this.label);
  final String apiValue;
  final String label;

  /// Unknown or missing values fall back to [idle].
  static EnergyState parse(Object? raw) =>
      values.firstWhere((s) => s.apiValue == raw, orElse: () => idle);
}

enum BuildupRisk {
  low('low', 'Low'),
  moderate('moderate', 'Moderate'),
  high('high', 'High'),
  drainRecommended('drain_recommended', 'Drain Recommended');

  const BuildupRisk(this.apiValue, this.label);
  final String apiValue;
  final String label;

  /// Strict on purpose: an unknown risk must never silently look safe.
  static BuildupRisk parse(Object? raw) {
    for (final risk in values) {
      if (risk.apiValue == raw) return risk;
    }
    throw const ServerFailure();
  }
}

enum SkyCondition {
  clear('clear', 'Clear sky'),
  partlyCloudy('partly_cloudy', 'Partly cloudy'),
  overcast('overcast', 'Overcast'),
  unknown('unknown', '');

  const SkyCondition(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static SkyCondition parse(Object? raw) =>
      values.firstWhere((s) => s.apiValue == raw, orElse: () => unknown);
}

@immutable
class EnergyReading {
  const EnergyReading({
    required this.percent,
    required this.volts,
    required this.state,
  });

  final double percent;
  final double volts;
  final EnergyState state;

  /// 0.0 to 1.0.
  double get fraction => (percent / 100).clamp(0.0, 1.0);

  factory EnergyReading.fromJson(Map<String, dynamic> json) => EnergyReading(
    percent: _double(json, 'percent'),
    volts: _double(json, 'volts'),
    state: EnergyState.parse(json['state']),
  );
}

@immutable
class WaterProduction {
  const WaterProduction({
    required this.madeTodayLiters,
    required this.litersPerHour,
  });

  final double madeTodayLiters;
  final double litersPerHour;

  factory WaterProduction.fromJson(Map<String, dynamic> json) =>
      WaterProduction(
        madeTodayLiters: _double(json, 'madeTodayLiters'),
        litersPerHour: _double(json, 'litersPerHour'),
      );
}

@immutable
class SaltReading {
  const SaltReading({required this.ppm, required this.limitPpm});

  final int ppm;
  final int limitPpm;

  int get percentOfLimit => limitPpm <= 0 ? 0 : (ppm / limitPpm * 100).round();

  bool get isOverLimit => limitPpm > 0 && ppm > limitPpm;

  factory SaltReading.fromJson(Map<String, dynamic> json) => SaltReading(
    ppm: _double(json, 'ppm').round(),
    limitPpm: _double(json, 'limitPpm').round(),
  );
}

/// When chamber 2 is expected to drain its brine toward chamber 3.
@immutable
class DrainWindow {
  const DrainWindow({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  factory DrainWindow.fromJson(Map<String, dynamic> json) =>
      DrainWindow(start: _date(json, 'start'), end: _date(json, 'end'));
}

@immutable
class DashboardSnapshot {
  const DashboardSnapshot({
    required this.energy,
    required this.water,
    required this.salt,
    required this.temperatureCelsius,
    required this.sunlightWm2,
    required this.sky,
    required this.buildupRisk,
    required this.nextDrain,
    required this.updatedAt,
  });

  final EnergyReading energy;
  final WaterProduction water;
  final SaltReading salt;
  final double temperatureCelsius;
  final double sunlightWm2;
  final SkyCondition sky;
  final BuildupRisk buildupRisk;

  /// null = no drain scheduled.
  final DrainWindow? nextDrain;
  final DateTime updatedAt;

  /// The only place that knows the backend's JSON keys.
  factory DashboardSnapshot.fromJson(Map<String, dynamic> json) {
    final nextDrain = json['nextDrain'];

    return DashboardSnapshot(
      energy: EnergyReading.fromJson(_map(json, 'energy')),
      water: WaterProduction.fromJson(_map(json, 'water')),
      salt: SaltReading.fromJson(_map(json, 'salt')),
      temperatureCelsius: _double(json, 'temperatureCelsius'),
      sunlightWm2: _double(json, 'sunlightWm2'),
      sky: SkyCondition.parse(json['sky']),
      buildupRisk: BuildupRisk.parse(json['buildupRisk']),
      nextDrain: nextDrain is Map<String, dynamic>
          ? DrainWindow.fromJson(nextDrain)
          : null,
      updatedAt: json['updatedAt'] == null
          ? DateTime.now()
          : _date(json, 'updatedAt'),
    );
  }
}

// Parsing helpers: a missing or wrongly typed field becomes a ServerFailure,
// which the UI shows as an error card instead of crashing.
Map<String, dynamic> _map(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is Map<String, dynamic>) return value;
  throw const ServerFailure();
}

double _double(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value.toDouble();
  throw const ServerFailure();
}

DateTime _date(Map<String, dynamic> json, String key) {
  final value = json[key];
  final parsed = value is String ? DateTime.tryParse(value) : null;
  if (parsed == null) throw const ServerFailure();
  return parsed.toLocal();
}
