/// Display formatting shared by screens. No intl dependency needed.
abstract final class Formatters {
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// 24573 -> "24,573".
  static String number(num value) => value.round().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );

  /// 3.8412 -> "3.8".
  static String decimal(num value, {int digits = 1}) =>
      value.toStringAsFixed(digits);

  /// "09:05".
  static String clock(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  /// "16:10–16:40".
  static String timeRange(DateTime start, DateTime end) =>
      '${clock(start)}–${clock(end)}';

  /// "Today", "Tomorrow" or "12 Nov".
  static String relativeDay(DateTime time, {DateTime? now}) {
    final current = now ?? DateTime.now();
    // UTC midnights so daylight-saving shifts can't skew the day count.
    final today = DateTime.utc(current.year, current.month, current.day);
    final day = DateTime.utc(time.year, time.month, time.day);

    return switch (day.difference(today).inDays) {
      0 => 'Today',
      1 => 'Tomorrow',
      _ => '${day.day} ${_months[day.month - 1]}',
    };
  }

  /// 4.7 -> "4.7 L", 1000 -> "1,000 L".
  static String liters(num value) => value == value.roundToDouble()
      ? '${number(value)} L'
      : '${decimal(value)} L';

  static String ppm(num value) => '${number(value)} ppm';

  /// Duration(hours: 6, minutes: 48) -> "6 h 48 min".
  static String duration(Duration value) {
    final hours = value.inHours;
    final minutes = value.inMinutes % 60;
    return hours == 0 ? '$minutes min' : '$hours h $minutes min';
  }

  /// "Today 14:32", "Yesterday 09:05" or "12 Nov 14:32".
  static String relativeDayTime(DateTime time, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final day = DateTime(time.year, time.month, time.day);

    return switch (today.difference(day).inDays) {
      0 => 'Today ${clock(time)}',
      1 => 'Yesterday ${clock(time)}',
      _ => '${day.day} ${_months[day.month - 1]} ${clock(time)}',
    };
  }
}
