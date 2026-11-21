import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Uang selalu integer rupiah. Format tampilan mengikuti Figma:
/// `Rp 2.447.000` (titik sebagai pemisah ribuan, tanpa desimal).
String formatRupiah(int amount) => NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
).format(amount);

/// `Rp 92k` — dipakai footer Insight supaya muat satu baris.
String formatRupiahCompact(int amount) => 'Rp ${(amount / 1000).round()}k';

/// `312.000` tanpa prefix, untuk isi field harga.
String formatThousands(int amount) =>
    NumberFormat.decimalPattern('id_ID').format(amount);

/// Mengetik harga selalu menampilkan pemisah ribuan seperti Figma.
class ThousandsInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();

    final amount = int.tryParse(digits);
    if (amount == null) return oldValue;

    final formatted = formatThousands(amount);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
