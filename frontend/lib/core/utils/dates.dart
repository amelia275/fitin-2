import 'package:intl/intl.dart';

/// Format tanggal yang dipakai layar detail & log wear.
/// Nama bulan mengikuti locale aktif (en default, id tersedia).
String formatDayMonthYear(DateTime date, {String locale = 'en'}) =>
    DateFormat('d MMM yyyy', locale).format(date);

String formatWeekdayDayMonth(DateTime date, {String locale = 'en'}) =>
    DateFormat('EEE, d MMM', locale).format(date);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// `Mar 2025` untuk copy `Member since Mar 2025`.
const _englishMonths = [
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

String formatMonthYear(DateTime date) =>
    '${_englishMonths[date.month - 1]} ${date.year}';

/// Nama bulan sebelumnya untuk copy `+6 vs Sept`.
/// `Sept` sengaja dipakai (bukan `Sep`) mengikuti Figma.
String previousMonthName(DateTime now, {String locale = 'en'}) {
  final month = DateTime(now.year, now.month - 1).month;
  const en = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sept',
    'Oct',
    'Nov',
    'Dec',
  ];
  const id = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return (locale == 'id' ? id : en)[month - 1];
}

/// `1st`, `2nd`, `3rd`, `12th`, `13th`, `21st`.
/// Flutter ICU tidak mendukung `selectordinal`, jadi dihitung di Dart.
String ordinal(int value) {
  final remainder100 = value % 100;
  if (remainder100 >= 11 && remainder100 <= 13) return '${value}th';

  return switch (value % 10) {
    1 => '${value}st',
    2 => '${value}nd',
    3 => '${value}rd',
    _ => '${value}th',
  };
}
