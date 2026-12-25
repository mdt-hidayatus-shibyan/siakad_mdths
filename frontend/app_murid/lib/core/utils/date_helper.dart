import 'package:intl/intl.dart';

class DateHelper {
  DateHelper._();

  static String toYmd(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String toDmy(DateTime date) {
    return DateFormat('dd-MM-yyyy').format(date);
  }

  static String formatIndonesian(DateTime date) {
    const days = [
      'Minggu',
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
    ];
    const months = [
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

    final dayName = days[date.weekday % 7];
    final monthName = months[date.month - 1];

    return '$dayName, ${date.day} $monthName ${date.year}';
  }

  static String formatTanggalIndo(DateTime date) => formatIndonesian(date);

  static String formatRupiah(num amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }
}
