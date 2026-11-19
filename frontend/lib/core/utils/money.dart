import 'package:intl/intl.dart';

/// Uang selalu integer rupiah. Format tampilan mengikuti Figma:
/// `Rp 2.447.000` (titik sebagai pemisah ribuan, tanpa desimal).
String formatRupiah(int amount) => NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
).format(amount);
