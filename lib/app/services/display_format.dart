abstract final class DisplayFormat {
  static const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static String date(DateTime value) =>
      '${value.day} ${months[value.month - 1]} ${value.year}';
  static String weekdayDate(DateTime value) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return '${weekdays[value.weekday - 1]}, ${date(value)}';
  }

  static String movies(int count) =>
      '$count ${count == 1 ? 'movie' : 'movies'}';

  static String rating(double value) => value.toStringAsFixed(1);
}
