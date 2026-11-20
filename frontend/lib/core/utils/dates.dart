import 'package:intl/intl.dart';

/// Format tanggal yang dipakai layar detail & log wear.
/// Nama bulan mengikuti locale aktif (en default, id tersedia).
String formatDayMonthYear(DateTime date, {String locale = 'en'}) =>
    DateFormat('d MMM yyyy', locale).format(date);

String formatWeekdayDayMonth(DateTime date, {String locale = 'en'}) =>
    DateFormat('EEE, d MMM', locale).format(date);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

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
