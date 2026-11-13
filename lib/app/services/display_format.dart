abstract final class DisplayFormat {
  static const months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  static String date(DateTime value) =>
      '${value.day} ${months[value.month - 1]} ${value.year}';
  static String weekdayDate(DateTime value) {
    const weekdays = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    return '${weekdays[value.weekday - 1]}, ${date(value)}';
  }

  static String rating(double value) =>
      value.toStringAsFixed(1).replaceAll('.', ',');
}
