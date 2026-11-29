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

  static String liters(num value) => '${number(value)} L';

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
    final clock =
        '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';

    return switch (today.difference(day).inDays) {
      0 => 'Today $clock',
      1 => 'Yesterday $clock',
      _ => '${day.day} ${_months[day.month - 1]} $clock',
    };
  }
}
