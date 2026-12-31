import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import '../../data/models/penjualan_koperasi_model.dart';
import '../utils/currency_helper.dart';

class ThermalPrinterService {
  ThermalPrinterService._();
  static final ThermalPrinterService instance = ThermalPrinterService._();

  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> get isBluetoothEnabled async {
    if (!isSupported) return false;
    try {
      return await PrintBluetoothThermal.bluetoothEnabled;
    } catch (_) {
      return false;
    }
  }

  Future<bool> get isConnected async {
    if (!isSupported) return false;
    try {
      return await PrintBluetoothThermal.connectionStatus;
    } catch (_) {
      return false;
    }
  }

  Future<List<BluetoothInfo>> getPairedDevices() async {
    if (!isSupported) return [];
    try {
      return await PrintBluetoothThermal.pairedBluetooths;
    } catch (_) {
      return [];
    }
  }

  Future<bool> connect(String macAddress) async {
    if (!isSupported) return false;
    try {
      return await PrintBluetoothThermal.connect(
        macPrinterAddress: macAddress,
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> disconnect() async {
    if (!isSupported) return true;
    try {
      return await PrintBluetoothThermal.disconnect;
    } catch (_) {
      return false;
    }
  }

  Future<bool> printTest({int paperSizeMm = 58}) async {
    if (!isSupported) return false;
    final connected = await isConnected;
    if (!connected) return false;

    final profile = await CapabilityProfile.load();
    final paper = paperSizeMm == 80 ? PaperSize.mm80 : PaperSize.mm58;
    final generator = Generator(paper, profile);
    final List<int> bytes = [];

    bytes.addAll(
      generator.text(
        'KOPERASI MADRASAH',
        styles: const PosStyles(
          align: PosAlign.center,
          bold: true,
          height: PosTextSize.size2,
        ),
      ),
    );
    bytes.addAll(
      generator.text(
        'MDT HIDAYATUS SHIBYAN',
        styles: const PosStyles(align: PosAlign.center, bold: true),
      ),
    );
    bytes.addAll(generator.hr());
    bytes.addAll(
      generator.text(
        'TEST PRINT BERHASIL',
        styles: const PosStyles(align: PosAlign.center, bold: true),
      ),
    );
    bytes.addAll(
      generator.text(
        'Ukuran Kertas: ${paperSizeMm}mm',
        styles: const PosStyles(align: PosAlign.center),
      ),
    );
    bytes.addAll(generator.hr());
    bytes.addAll(generator.feed(2));
    bytes.addAll(generator.cut());

    return await PrintBluetoothThermal.writeBytes(bytes);
  }

  Future<bool> printStruk(
    PenjualanKoperasiModel nota, {
    int paperSizeMm = 58,
  }) async {
    if (!isSupported) return false;
    final connected = await isConnected;
    if (!connected) return false;

    final profile = await CapabilityProfile.load();
    final paper = paperSizeMm == 80 ? PaperSize.mm80 : PaperSize.mm58;
    final generator = Generator(paper, profile);
    final List<int> bytes = [];

    bytes.addAll(
      generator.text(
        'KOPERASI MADRASAH',
        styles: const PosStyles(
          align: PosAlign.center,
          bold: true,
          height: PosTextSize.size2,
        ),
      ),
    );
    bytes.addAll(
      generator.text(
        'MDT HIDAYATUS SHIBYAN',
        styles: const PosStyles(align: PosAlign.center, bold: true),
      ),
    );
    bytes.addAll(generator.hr());
    bytes.addAll(generator.text('Nota   : ${nota.nomorNota}'));
    bytes.addAll(generator.text('Tgl    : ${nota.tanggalFormatted}'));
    bytes.addAll(generator.text('Kasir  : ${nota.petugasNama}'));
    bytes.addAll(
      generator.text('Pembeli: ${nota.namaPelanggan} (${nota.jenisPelanggan})'),
    );
    bytes.addAll(generator.hr());

    for (final item in nota.details) {
      bytes.addAll(
        generator.text(
          item.namaItem,
          styles: const PosStyles(bold: true),
        ),
      );
      bytes.addAll(
        generator.row([
          PosColumn(
            text:
                '${item.jumlah} x ${CurrencyHelper.formatPlain(item.hargaJual)}',
            width: 7,
          ),
          PosColumn(
            text: CurrencyHelper.formatPlain(item.subtotal),
            width: 5,
            styles: const PosStyles(align: PosAlign.right),
          ),
        ]),
      );
    }

    bytes.addAll(generator.hr());
    bytes.addAll(
      generator.row([
        PosColumn(text: 'Subtotal', width: 6),
        PosColumn(
          text: CurrencyHelper.formatPlain(nota.subtotal),
          width: 6,
          styles: const PosStyles(align: PosAlign.right),
        ),
      ]),
    );
    if (nota.diskon > 0) {
      bytes.addAll(
        generator.row([
          PosColumn(text: 'Diskon', width: 6),
          PosColumn(
            text: '-${CurrencyHelper.formatPlain(nota.diskon)}',
            width: 6,
            styles: const PosStyles(align: PosAlign.right),
          ),
        ]),
      );
    }
    bytes.addAll(
      generator.row([
        PosColumn(
          text: 'TOTAL',
          width: 6,
          styles: const PosStyles(bold: true),
        ),
        PosColumn(
          text: CurrencyHelper.formatRupiah(nota.totalAkhir),
          width: 6,
          styles: const PosStyles(align: PosAlign.right, bold: true),
        ),
      ]),
    );

    bytes.addAll(generator.text('Metode : ${nota.metodeLabel}'));
    if (nota.metodePembayaran == 'Tunai') {
      bytes.addAll(
        generator.row([
          PosColumn(text: 'Bayar', width: 6),
          PosColumn(
            text: CurrencyHelper.formatPlain(nota.nominalBayar),
            width: 6,
            styles: const PosStyles(align: PosAlign.right),
          ),
        ]),
      );
      bytes.addAll(
        generator.row([
          PosColumn(text: 'Kembali', width: 6),
          PosColumn(
            text: CurrencyHelper.formatPlain(nota.kembalian),
            width: 6,
            styles: const PosStyles(align: PosAlign.right),
          ),
        ]),
      );
    }
    if (nota.saldoTabunganTerakhir != null) {
      bytes.addAll(
        generator.text(
          'Sisa Tab: ${CurrencyHelper.formatRupiah(nota.saldoTabunganTerakhir!)}',
        ),
      );
    }
    bytes.addAll(
      generator.text(
        'Status : ${nota.status == "Dibatalkan" ? "DIBATALKAN" : (nota.statusPembayaran == "Lunas" ? "LUNAS" : "BELUM LUNAS / HUTANG")}',
        styles: const PosStyles(bold: true),
      ),
    );
    bytes.addAll(generator.hr());
    bytes.addAll(
      generator.text(
        'Terima kasih atas kunjungan',
        styles: const PosStyles(align: PosAlign.center),
      ),
    );
    bytes.addAll(
      generator.text(
        'Semoga berkah & bermanfaat',
        styles: const PosStyles(align: PosAlign.center),
      ),
    );
    bytes.addAll(generator.feed(2));
    bytes.addAll(generator.cut());

    return await PrintBluetoothThermal.writeBytes(bytes);
  }
}
