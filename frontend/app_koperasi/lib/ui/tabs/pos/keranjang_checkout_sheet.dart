import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../data/models/penjualan_koperasi_model.dart';
import '../../../providers/dashboard_provider.dart';
import '../../../providers/pos_provider.dart';
import '../../../providers/printer_provider.dart';
import '../../widgets/status_badge_chip.dart';
import 'struk_transaksi_screen.dart';

class KeranjangCheckoutSheet extends StatefulWidget {
  const KeranjangCheckoutSheet({super.key});

  @override
  State<KeranjangCheckoutSheet> createState() => _KeranjangCheckoutSheetState();
}

class _KeranjangCheckoutSheetState extends State<KeranjangCheckoutSheet> {
  final _diskonCtrl = TextEditingController();
  final _bayarCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final pos = context.read<PosProvider>();
    if (pos.diskonGlobal > 0) {
      _diskonCtrl.text = pos.diskonGlobal.round().toString();
    }
    _bayarCtrl.text = pos.totalAkhir.round().toString();
    _catatanCtrl.text = pos.catatan;
  }

  @override
  void dispose() {
    _diskonCtrl.dispose();
    _bayarCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleCheckout() async {
    final pos = context.read<PosProvider>();
    if (pos.isSubmitting) return;

    if (pos.metodePembayaran == 'Potong_Tabungan') {
      if (!pos.canUsePotongTabungan) {
        _showError('Pilih pelanggan Murid/Ustadz yang memiliki tabungan aktif.');
        return;
      }
      if (!pos.isSaldoTabunganCukup) {
        _showError('Saldo tabungan pelanggan tidak mencukupi.');
        return;
      }
    }

    double nominalBayar = pos.totalAkhir;
    if (pos.metodePembayaran == 'Tunai') {
      nominalBayar = CurrencyHelper.parseInput(_bayarCtrl.text);
      if (nominalBayar < pos.totalAkhir) {
        _showError('Nominal uang tunai kurang dari total belanja.');
        return;
      }
    } else if (pos.metodePembayaran == 'Hutang') {
      nominalBayar = 0;
    }

    HapticHelper.medium();
    final PenjualanKoperasiModel? nota = await pos.submitCheckout(
      nominalBayar: nominalBayar,
      catatanOverride: _catatanCtrl.text,
    );

    if (!mounted) return;
    if (nota != null) {
      HapticHelper.confirmSuccess();
      context.read<DashboardProvider>().fetchDashboard();

      final printer = context.read<PrinterProvider>();
      if (printer.autoPrint && printer.isConnected) {
        printer.printNota(nota);
      }

      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => StrukTransaksiScreen(nota: nota),
        ),
      );
    } else {
      HapticHelper.warning();
      _showError(pos.errorMessage ?? 'Transaksi gagal diproses.');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final bayarVal = CurrencyHelper.parseInput(_bayarCtrl.text);
    final kembalian = (bayarVal - pos.totalAkhir).clamp(0, double.infinity);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Keranjang & Checkout (${pos.totalQty})',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TextButton(
                  onPressed: pos.cart.isEmpty
                      ? null
                      : () {
                          pos.clearTransaction();
                          Navigator.pop(context);
                        },
                  child: Text(
                    'Kosongkan',
                    style: TextStyle(color: cs.error),
                  ),
                ),
              ],
            ),
            const Divider(),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Daftar Item Keranjang
                    ...pos.cart.map(
                      (item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.nama,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  Text(
                                    '${CurrencyHelper.formatRupiah(item.hargaJual)} / ${item.satuan}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                IconButton.filledTonal(
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () {
                                    HapticHelper.light();
                                    pos.decrementCartItem(item.uniqueKey);
                                    _bayarCtrl.text =
                                        pos.totalAkhir.round().toString();
                                  },
                                  icon: const Icon(Icons.remove_rounded, size: 16),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Text(
                                    '${item.jumlah}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                IconButton.filledTonal(
                                  visualDensity: VisualDensity.compact,
                                  onPressed: item.jumlah >= item.maxStok
                                      ? null
                                      : () {
                                          HapticHelper.light();
                                          pos.incrementCartItem(item.uniqueKey);
                                          _bayarCtrl.text =
                                              pos.totalAkhir.round().toString();
                                        },
                                  icon: const Icon(Icons.add_rounded, size: 16),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 22),

                    // Diskon & Ringkasan
                    TextField(
                      controller: _diskonCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (v) {
                        pos.setDiskonGlobal(CurrencyHelper.parseInput(v));
                        _bayarCtrl.text = pos.totalAkhir.round().toString();
                      },
                      decoration: const InputDecoration(
                        labelText: 'Diskon Global Nota (Rp)',
                        prefixIcon: Icon(Icons.discount_outlined),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Metode Pembayaran
                    Text(
                      'Metode Pembayaran',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _methodChip(pos, 'Tunai', 'Tunai', Icons.payments_outlined),
                        _methodChip(
                          pos,
                          'Potong_Tabungan',
                          'Potong Tabungan',
                          Icons.savings_outlined,
                          enabled: pos.canUsePotongTabungan,
                        ),
                        _methodChip(pos, 'QRIS', 'QRIS', Icons.qr_code_2_rounded),
                        _methodChip(
                          pos,
                          'Transfer',
                          'Transfer',
                          Icons.account_balance_outlined,
                        ),
                        _methodChip(
                          pos,
                          'Hutang',
                          'Hutang / Tempo',
                          Icons.schedule_rounded,
                        ),
                      ],
                    ),
                    if (pos.metodePembayaran == 'Potong_Tabungan' &&
                        pos.selectedPelanggan != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: pos.isSaldoTabunganCukup
                              ? const Color(0xFFD1F4DB).withValues(alpha: 0.35)
                              : const Color(0xFFFEE2E2).withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Saldo Tabungan ${pos.selectedPelanggan!.nama}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            StatusBadgeChip(
                              label: CurrencyHelper.formatRupiah(
                                pos.selectedPelanggan!.saldoTabungan,
                              ),
                              tone: pos.isSaldoTabunganCukup
                                  ? BadgeTone.success
                                  : BadgeTone.danger,
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (pos.metodePembayaran == 'Tunai') ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _bayarCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Uang Tunai Diterima (Rp)',
                          prefixIcon: Icon(Icons.money_rounded),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          ActionChip(
                            label: const Text('Uang Pas'),
                            onPressed: () {
                              _bayarCtrl.text = pos.totalAkhir.round().toString();
                              setState(() {});
                            },
                          ),
                          for (final nom in [10000, 20000, 50000, 100000])
                            ActionChip(
                              label: Text(CurrencyHelper.formatCompact(nom)),
                              onPressed: () {
                                _bayarCtrl.text = nom.toString();
                                setState(() {});
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Kembalian',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            CurrencyHelper.formatRupiah(kembalian),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: cs.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextField(
                      controller: _catatanCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Catatan Nota (Opsional)',
                        prefixIcon: Icon(Icons.notes_rounded),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.only(top: 10),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.4)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Tagihan',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          CurrencyHelper.formatRupiah(pos.totalAkhir),
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: cs.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: pos.isSubmitting || pos.cart.isEmpty
                        ? null
                        : _handleCheckout,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    icon: pos.isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_rounded),
                    label: Text(
                      pos.isSubmitting ? 'Memproses...' : 'Bayar Sekarang',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _methodChip(
    PosProvider pos,
    String value,
    String label,
    IconData icon, {
    bool enabled = true,
  }) {
    final selected = pos.metodePembayaran == value;
    return ChoiceChip(
      selected: selected,
      onSelected: enabled
          ? (_) {
              HapticHelper.segmentTick();
              pos.setMetodePembayaran(value);
              if (value == 'Tunai') {
                _bayarCtrl.text = pos.totalAkhir.round().toString();
              }
            }
          : null,
      avatar: Icon(icon, size: 16),
      label: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}
