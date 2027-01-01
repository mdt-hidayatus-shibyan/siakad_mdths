import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/penjualan_koperasi_model.dart';
import '../../../providers/printer_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/status_badge_chip.dart';
import '../akun/pengaturan_printer_screen.dart';

class StrukTransaksiScreen extends StatelessWidget {
  final PenjualanKoperasiModel nota;

  const StrukTransaksiScreen({super.key, required this.nota});

  Future<void> _printPdf(BuildContext context) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll57,
        margin: const pw.EdgeInsets.all(8),
        build: (pw.Context ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Text(
                'KOPERASI MADRASAH',
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
              ),
              pw.Text(
                'MDT HIDAYATUS SHIBYAN',
                textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(fontSize: 9),
              ),
              pw.Divider(thickness: 0.6),
              pw.Text('Nota: ${nota.nomorNota}', style: const pw.TextStyle(fontSize: 8)),
              pw.Text('Tgl : ${nota.tanggalFormatted}', style: const pw.TextStyle(fontSize: 8)),
              pw.Text('Kasir: ${nota.petugasNama}', style: const pw.TextStyle(fontSize: 8)),
              pw.Text(
                'Pembeli: ${nota.namaPelanggan} (${nota.jenisPelanggan})',
                style: const pw.TextStyle(fontSize: 8),
              ),
              pw.Divider(thickness: 0.6),
              ...nota.details.map(
                (d) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 3),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        d.namaItem,
                        style: pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            '${d.jumlah} x ${CurrencyHelper.formatPlain(d.hargaJual)}',
                            style: const pw.TextStyle(fontSize: 8),
                          ),
                          pw.Text(
                            CurrencyHelper.formatPlain(d.subtotal),
                            style: const pw.TextStyle(fontSize: 8),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              pw.Divider(thickness: 0.6),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Subtotal', style: const pw.TextStyle(fontSize: 8)),
                  pw.Text(
                    CurrencyHelper.formatPlain(nota.subtotal),
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ],
              ),
              if (nota.diskon > 0)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Diskon', style: const pw.TextStyle(fontSize: 8)),
                    pw.Text(
                      '-${CurrencyHelper.formatPlain(nota.diskon)}',
                      style: const pw.TextStyle(fontSize: 8),
                    ),
                  ],
                ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'TOTAL',
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    CurrencyHelper.formatRupiah(nota.totalAkhir),
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 3),
              pw.Text(
                'Metode: ${nota.metodeLabel}',
                style: const pw.TextStyle(fontSize: 8),
              ),
              if (nota.metodePembayaran == 'Tunai')
                pw.Text(
                  'Bayar: ${CurrencyHelper.formatPlain(nota.nominalBayar)} | Kembali: ${CurrencyHelper.formatPlain(nota.kembalian)}',
                  style: const pw.TextStyle(fontSize: 8),
                ),
              pw.Divider(thickness: 0.6),
              pw.Text(
                'Terima kasih atas kunjungan\nSemoga berkah & bermanfaat',
                textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(fontSize: 8),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      name: 'Struk_${nota.nomorNota}.pdf',
      onLayout: (_) async => doc.save(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final printer = context.watch<PrinterProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Struk Transaksi',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final hPad = ResponsiveLayout.horizontalPadding(constraints.maxWidth);
          final isTwoCol = constraints.maxWidth >= 760;

          final statusHeader = Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: nota.isDibatalkan
                        ? cs.errorContainer
                        : cs.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    nota.isDibatalkan
                        ? Icons.cancel_rounded
                        : Icons.check_circle_rounded,
                    size: 40,
                    color: nota.isDibatalkan ? cs.error : cs.primary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  nota.isDibatalkan
                      ? 'Transaksi Dibatalkan'
                      : 'Transaksi Berhasil!',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  nota.nomorNota,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );

          final receiptCard = GlassCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'KOPERASI MADRASAH\nMDT HIDAYATUS SHIBYAN',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                const Divider(height: 22),
                _rowInfo('Tanggal', nota.tanggalFormatted),
                _rowInfo('Kasir', nota.petugasNama),
                _rowInfo(
                  'Pelanggan',
                  '${nota.namaPelanggan} (${nota.jenisPelanggan})',
                ),
                _rowInfo('Metode', nota.metodeLabel),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Status',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    StatusBadgeChip(
                      label: nota.isDibatalkan
                          ? 'Dibatalkan'
                          : (nota.isLunas ? 'Lunas' : 'Belum Lunas / Hutang'),
                      tone: nota.isDibatalkan
                          ? BadgeTone.danger
                          : (nota.isLunas
                                ? BadgeTone.success
                                : BadgeTone.warning),
                    ),
                  ],
                ),
                const Divider(height: 22),
                ...nota.details.map(
                  (d) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                d.namaItem,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                '${d.jumlah} ${d.satuan} x ${CurrencyHelper.formatRupiah(d.hargaJual)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          CurrencyHelper.formatRupiah(d.subtotal),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 22),
                _rowInfo('Subtotal', CurrencyHelper.formatRupiah(nota.subtotal)),
                if (nota.diskon > 0)
                  _rowInfo(
                    'Diskon',
                    '-${CurrencyHelper.formatRupiah(nota.diskon)}',
                  ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOTAL',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      CurrencyHelper.formatRupiah(nota.totalAkhir),
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        color: cs.primary,
                      ),
                    ),
                  ],
                ),
                if (nota.metodePembayaran == 'Tunai') ...[
                  const SizedBox(height: 6),
                  _rowInfo(
                    'Uang Tunai',
                    CurrencyHelper.formatRupiah(nota.nominalBayar),
                  ),
                  _rowInfo(
                    'Kembalian',
                    CurrencyHelper.formatRupiah(nota.kembalian),
                  ),
                ],
                if (nota.saldoTabunganTerakhir != null) ...[
                  const SizedBox(height: 6),
                  _rowInfo(
                    'Sisa Saldo Tabungan',
                    CurrencyHelper.formatRupiah(nota.saldoTabunganTerakhir!),
                  ),
                ],
              ],
            ),
          );

          final actionButtons = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.icon(
                onPressed: printer.isPrinting
                    ? null
                    : () async {
                        HapticHelper.light();
                        if (!printer.isConnected) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PengaturanPrinterScreen(),
                            ),
                          );
                          return;
                        }
                        final ok = await printer.printNota(nota);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? 'Struk berhasil dicetak ke ${printer.connectedName}.'
                                  : 'Gagal mencetak struk. Periksa koneksi printer.',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: const Icon(Icons.print_rounded),
                label: Text(
                  printer.isConnected
                      ? 'Cetak Struk Thermal (${printer.paperSizeMm}mm)'
                      : 'Hubungkan Printer Bluetooth',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _printPdf(context),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('Cetak / Bagikan Struk PDF'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Selesai & Kembali ke Kasir'),
              ),
            ],
          );

          if (isTwoCol) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 32),
              child: ResponsiveCenter(
                maxWidth: 960,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: receiptCard),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          GlassCard(
                            padding: const EdgeInsets.all(20),
                            child: statusHeader,
                          ),
                          const SizedBox(height: 16),
                          actionButtons,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 32),
            children: [
              ResponsiveCenter(
                maxWidth: 560,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    statusHeader,
                    const SizedBox(height: 18),
                    receiptCard,
                    const SizedBox(height: 18),
                    actionButtons,
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _rowInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12.5)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
