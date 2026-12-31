import 'package:flutter_test/flutter_test.dart';
import 'package:app_koperasi/core/utils/currency_helper.dart';

void main() {
  test('CurrencyHelper formats Rupiah and parses numeric strings', () {
    expect(CurrencyHelper.formatRupiah(15000), 'Rp 15.000');
    expect(CurrencyHelper.parseInput('Rp 25.000'), 25000);
  });
}
