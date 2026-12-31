import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../data/models/penjualan_koperasi_model.dart';
import '../../../providers/dashboard_provider.dart';
import '../../../providers/transaksi_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/status_badge_chip.dart';
import '../pos/struk_transaksi_screen.dart';

class DetailTransaksiScreen extends StatefulWidget {
  final int transaksiId;
  const DetailTransaksiScreen({super.key, required this.transaksiId});

  @override
  State<DetailTransaksiScreen> createState() => _DetailTransaksiScreenState();
}

class _DetailTransaksiScreenState extends State<DetailTransaksiScreen> {
  PenjualanKoperasiModel? _nota;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await context.read<TransaksiProvider>().fetchDetail(
      widget.transaksiId,
    );
    if (mounted) {
      setState(() {
        _nota = res;
        _loading = false;
      });
    }
  }

  Future<void> _showLunasiSheet() async {
    final nota = _nota;
    if (nota == null) return;

    String metode = 'Tunai';
    final bayarCtrl = TextEditingController(
      text: nota.totalAkhir.round().toString(),
    );
    final catatanCtrl = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final prov = ctx.watch<TransaksiProvider>();
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Lunasi Piutang ${nota.nomorNota}',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tagihan: ${CurrencyHelper.formatRupiah(nota.totalAkhir)}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final m in [
                      ('Tunai', 'Tunai'),
                      ('Potong_Tabungan', 'Potong Tabungan'),
                      ('QRIS', 'QRIS'),
                      ('Transfer', 'Transfer'),
                    ])
                      ChoiceChip(
                        label: Text(m.$2),
                        selected: metode == m.$1,
                        onSelected: (_) => setModalState(() => metode = m.$1),
                      ),
                  ],
                ),
                if (metode == 'Tunai') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: bayarCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nominal Uang Diterima (Rp)',
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: catatanCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Pelunasan (Opsional)',
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: prov.isSubmitting
                      ? null
                      : () async {
                          final msg = await ctx
                              .read<TransaksiProvider>()
                              .lunasiHutang(
                                id: nota.id,
                                metodePelunasan: metode,
                                nominalBayar: metode == 'Tunai'
                                    ? CurrencyHelper.parseInput(bayarCtrl.text)
                                    : nota.totalAkhir,
                                catatanPelunasan: catatanCtrl.text,
                              );
                          if (!ctx.mounted) return;
                          final errText =
                              ctx.read<TransaksiProvider>().errorMessage ??
                              'Pelunasan gagal.';
                          if (msg != null) {
                            HapticHelper.confirmSuccess();
                            Navigator.pop(ctx);
                            if (!mounted) return;
                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(SnackBar(content: Text(msg)));
                            context.read<DashboardProvider>().fetchDashboard();
                            _load();
                          } else {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(errText),
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.error,
                              ),
                            );
                          }
                        },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(
                    prov.isSubmitting ? 'Memproses...' : 'Konfirmasi Pelunasan',
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showBatalDialog() async {
    final nota = _nota;
    if (nota == null) return;
    final alasanCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan / Void Transaksi?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Stok produk/komponen paket akan dikembalikan otomatis, dan saldo tabungan akan di-refund jika metode Potong Tabungan.',
              style: TextStyle(fontSize: 12.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: alasanCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Alasan Pembatalan (Wajib)',
                hintText: 'Misal: Salah input item / transaksi ganda',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () async {
              final alasan = alasanCtrl.text.trim();
              if (alasan.isEmpty) return;
              final msg = await context.read<TransaksiProvider>().batalTransaksi(
                id: nota.id,
                alasan: alasan,
              );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              if (msg != null && mounted) {
                HapticHelper.warning();
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(msg)));
                context.read<DashboardProvider>().fetchDashboard();
                _load();
              }
            },
            child: const Text('Batalkan Nota'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final nota = _nota;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          nota?.nomorNota ?? 'Detail Nota',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (nota != null)
            IconButton(
              tooltip: 'Cetak / Struk',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StrukTransaksiScreen(nota: nota),
                  ),
                );
              },
              icon: const Icon(Icons.print_rounded),
            ),
        ],
      ),
      body: _loading
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: ShimmerLoadingList(count: 4),
            )
          : nota == null
          ? const Center(child: Text('Nota tidak ditemukan.'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            nota.namaPelanggan,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          StatusBadgeChip(
                            label: nota.isDibatalkan
                                ? 'Dibatalkan'
                                : (nota.isLunas ? 'Lunas' : 'Piutang'),
                            tone: nota.isDibatalkan
                                ? BadgeTone.danger
                                : (nota.isLunas
                                      ? BadgeTone.success
                                      : BadgeTone.warning),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${nota.jenisPelanggan} • ${nota.tanggalFormatted} • Kasir: ${nota.petugasNama}',
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const Divider(height: 20),
                      _kv('Metode Pembayaran', nota.metodeLabel),
                      _kv('Subtotal', CurrencyHelper.formatRupiah(nota.subtotal)),
                      if (nota.diskon > 0)
                        _kv('Diskon', '-${CurrencyHelper.formatRupiah(nota.diskon)}'),
                      _kv(
                        'Total Akhir',
                        CurrencyHelper.formatRupiah(nota.totalAkhir),
                        bold: true,
                      ),
                      _kv(
                        'Estimasi Laba Kotor',
                        CurrencyHelper.formatRupiah(nota.labaKotor),
                      ),
                      if (nota.catatan != null && nota.catatan!.isNotEmpty)
                        _kv('Catatan', nota.catatan!),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Rincian Item (${nota.details.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                ...nota.details.map(
                  (d) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  d.namaItem,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                CurrencyHelper.formatRupiah(d.subtotal),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${d.kodeItem} • ${d.jumlah} ${d.satuan} x ${CurrencyHelper.formatRupiah(d.hargaJual)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          if (d.rincianPaket.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerHighest.withValues(
                                  alpha: 0.5,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Komponen Paket:',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  ...d.rincianPaket.map(
                                    (k) => Text(
                                      '• ${k['nama_produk']} (${k['total_qty_keluar']} ${k['satuan']})',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (nota.isPiutang) ...[
                  FilledButton.icon(
                    onPressed: _showLunasiSheet,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.payments_rounded),
                    label: const Text('Lunasi Piutang Sekarang'),
                  ),
                  const SizedBox(height: 10),
                ],
                if (!nota.isDibatalkan)
                  OutlinedButton.icon(
                    onPressed: _showBatalDialog,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: cs.error,
                      side: BorderSide(color: cs.error),
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Batalkan / Void Transaksi'),
                  ),
              ],
            ),
    );
  }

  Widget _kv(String k, String v, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(fontSize: 12.5)),
          Flexible(
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: bold ? 14.5 : 12.5,
                fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
