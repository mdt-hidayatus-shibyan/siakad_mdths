import 'package:intl/intl.dart';

class CurrencyHelper {
  CurrencyHelper._();

  static final NumberFormat _idrFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static final NumberFormat _numberFormat = NumberFormat.decimalPattern('id_ID');

  static String formatRupiah(num value) {
    return _idrFormat.format(value.round());
  }

  static String formatPlain(num value) {
    return _numberFormat.format(value.round());
  }

  static String formatCompact(num value) {
    final absVal = value.abs();
    final sign = value < 0 ? '-' : '';
    if (absVal >= 1000000000) {
      return '${sign}Rp ${(absVal / 1000000000).toStringAsFixed(1)} M';
    }
    if (absVal >= 1000000) {
      return '${sign}Rp ${(absVal / 1000000).toStringAsFixed(1)} jt';
    }
    if (absVal >= 1000) {
      return '${sign}Rp ${(absVal / 1000).toStringAsFixed(0)} rb';
    }
    return formatRupiah(value);
  }

  static double parseInput(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) return 0;
    return double.tryParse(cleaned) ?? 0;
  }
}
