import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/pembelian_koperasi_model.dart';
import '../../../providers/dashboard_provider.dart';
import '../../../providers/pembelian_provider.dart';
import '../../../providers/pos_provider.dart';
import '../../../providers/produk_provider.dart';
import '../../../providers/stok_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/status_badge_chip.dart';
import 'form_pembelian_screen.dart';

class DetailPembelianScreen extends StatefulWidget {
  final int pembelianId;
  const DetailPembelianScreen({super.key, required this.pembelianId});

  @override
  State<DetailPembelianScreen> createState() => _DetailPembelianScreenState();
}

class _DetailPembelianScreenState extends State<DetailPembelianScreen> {
  PembelianKoperasiModel? _pb;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await context.read<PembelianProvider>().fetchDetail(
      widget.pembelianId,
    );
    if (mounted) {
      setState(() {
        _pb = data;
        _loading = false;
      });
    }
  }

  void _refreshRelatedProviders() {
    context.read<ProdukProvider>().fetchAll();
    context.read<PosProvider>().fetchKatalog();
    context.read<StokProvider>().fetchMutasi();
    context.read<DashboardProvider>().fetchDashboard();
  }

  Future<void> _openEdit() async {
    final pb = _pb;
    if (pb == null || pb.isDibatalkan) return;
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FormPembelianScreen(pembelian: pb),
      ),
    );
    if (updated == true && mounted) {
      _load();
    }
  }

  Future<void> _showLunasiSheet() async {
    final pb = _pb;
    if (pb == null) return;
    String metode = 'Tunai_Kas';
    final nominalCtrl = TextEditingController(
      text: pb.sisaHutang.round().toString(),
    );
    final catatanCtrl = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final prov = ctx.watch<PembelianProvider>();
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
                  'Lunasi Hutang Supplier',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${pb.supplier} • Sisa: ${CurrencyHelper.formatRupiah(pb.sisaHutang)}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: metode,
                  decoration: const InputDecoration(
                    labelText: 'Metode Pelunasan',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Tunai_Kas',
                      child: Text('Tunai Kas'),
                    ),
                    DropdownMenuItem(
                      value: 'Transfer_Bank',
                      child: Text('Transfer Bank'),
                    ),
                  ],
                  onChanged: (v) => setModalState(() => metode = v ?? 'Tunai_Kas'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nominalCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Nominal Bayar (Rp)',
                  ),
                ),
                const SizedBox(height: 10),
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
                          final msg = await ctx.read<PembelianProvider>().lunasi(
                            id: pb.id,
                            metodePelunasan: metode,
                            nominalBayar: CurrencyHelper.parseInput(
                              nominalCtrl.text,
                            ),
                            catatanPelunasan: catatanCtrl.text.trim(),
                          );
                          if (!ctx.mounted) return;
                          final errText =
                              ctx.read<PembelianProvider>().errorMessage ??
                              'Pelunasan gagal.';
                          Navigator.pop(ctx);
                          if (!mounted) return;
                          if (msg != null) {
                            HapticHelper.confirmSuccess();
                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(SnackBar(content: Text(msg)));
                            _load();
                          } else {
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
                    prov.isSubmitting
                        ? 'Memproses...'
                        : 'Konfirmasi Pelunasan',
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
    final pb = _pb;
    if (pb == null) return;
    final alasanCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan / Void Faktur Kulakan?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Penambahan stok dari faktur ini akan dikurangi kembali secara otomatis.',
              style: TextStyle(fontSize: 12.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: alasanCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Alasan Pembatalan (Wajib)',
                hintText: 'Contoh: Faktur ganda / retur ke supplier',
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
              final msg = await context.read<PembelianProvider>().batal(
                id: pb.id,
                alasan: alasan,
              );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              if (msg != null && mounted) {
                HapticHelper.warning();
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(msg)));
                _refreshRelatedProviders();
                _load();
              }
            },
            child: const Text('Batalkan Faktur'),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeleteDialog() async {
    final pb = _pb;
    if (pb == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Permanen Faktur Kulakan?'),
        content: Text(
          pb.isDibatalkan
              ? 'Faktur ${pb.nomorFaktur} akan dihapus permanen dari daftar.'
              : 'Faktur ${pb.nomorFaktur} akan dihapus permanen dan stok barang yang masuk dari faktur ini akan dikurangi kembali secara otomatis.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus Permanen'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    final msg = await context.read<PembelianProvider>().deletePembelian(pb.id);
    if (!mounted) return;
    if (msg != null) {
      HapticHelper.warning();
      _refreshRelatedProviders();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.read<PembelianProvider>().errorMessage ??
                'Gagal menghapus faktur.',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  void _previewFoto(String url) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            InteractiveViewer(
              child: CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.contain,
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton.filled(
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pb = _pb;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          pb?.nomorFaktur ?? 'Detail Faktur Kulakan',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (pb != null && !pb.isDibatalkan)
            IconButton(
              tooltip: 'Edit Faktur',
              onPressed: _openEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
          if (pb != null)
            IconButton(
              tooltip: 'Hapus Faktur',
              onPressed: _showDeleteDialog,
              icon: Icon(Icons.delete_outline_rounded, color: cs.error),
            ),
        ],
      ),
      body: _loading
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: ShimmerLoadingList(count: 4),
            )
          : pb == null
          ? const Center(child: Text('Faktur kulakan tidak ditemukan.'))
          : LayoutBuilder(
              builder: (context, constraints) {
                final hPad = ResponsiveLayout.horizontalPadding(
                  constraints.maxWidth,
                );
                final isTwoCol = constraints.maxWidth >= 800;

                final infoCard = GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              pb.supplier,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          StatusBadgeChip(
                            label: pb.isDibatalkan
                                ? 'Dibatalkan'
                                : (pb.isHutang ? 'Hutang Tempo' : 'Lunas'),
                            tone: pb.isDibatalkan
                                ? BadgeTone.danger
                                : (pb.isHutang
                                      ? BadgeTone.warning
                                      : BadgeTone.success),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${pb.nomorFaktur} • ${pb.tanggalFormatted}',
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const Divider(height: 20),
                      if (pb.nomorFakturSupplier != null &&
                          pb.nomorFakturSupplier!.isNotEmpty)
                        _kv('No. Faktur Supplier', pb.nomorFakturSupplier!),
                      _kv('Petugas Input', pb.petugasNama),
                      _kv('Metode Bayar', pb.metodeLabel),
                      if (pb.tanggalJatuhTempo != null &&
                          pb.tanggalJatuhTempo!.isNotEmpty)
                        _kv('Jatuh Tempo', pb.tanggalJatuhTempo!),
                      if (pb.tanggalPelunasan != null)
                        _kv(
                          'Dilunasi Pada',
                          '${pb.tanggalPelunasan} (${pb.petugasPelunasanNama ?? "-"})',
                        ),
                      const Divider(height: 18),
                      _kv(
                        'Subtotal Barang',
                        CurrencyHelper.formatRupiah(pb.totalNominal),
                      ),
                      if (pb.ongkir > 0)
                        _kv('Ongkir', CurrencyHelper.formatRupiah(pb.ongkir)),
                      if (pb.diskon > 0)
                        _kv(
                          'Diskon Grosir',
                          '-${CurrencyHelper.formatRupiah(pb.diskon)}',
                        ),
                      _kv(
                        'Grand Total',
                        CurrencyHelper.formatRupiah(pb.grandTotal),
                        bold: true,
                      ),
                      _kv(
                        'Sudah Dibayar',
                        CurrencyHelper.formatRupiah(pb.nominalBayar),
                      ),
                      if (pb.sisaHutang > 0)
                        _kv(
                          'Sisa Hutang',
                          CurrencyHelper.formatRupiah(pb.sisaHutang),
                          bold: true,
                          valueColor: const Color(0xFFB45309),
                        ),
                      if (pb.catatan != null && pb.catatan!.isNotEmpty) ...[
                        const Divider(height: 16),
                        _kv('Catatan', pb.catatan!),
                      ],
                    ],
                  ),
                );

                final fotoCard = pb.fotoFakturUrl == null
                    ? null
                    : GlassCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Bukti Foto Faktur Supplier',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 10),
                            GestureDetector(
                              onTap: () => _previewFoto(pb.fotoFakturUrl!),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: CachedNetworkImage(
                                  imageUrl: pb.fotoFakturUrl!,
                                  height: 180,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );

                final itemsAndActions = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Rincian Barang (${pb.details.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...pb.details.map(
                      (d) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GlassCard(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      d.namaProduk,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '${d.kodeProduk} • ${d.jumlah} ${d.satuan} x ${CurrencyHelper.formatRupiah(d.hargaBeliSatuan)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                    Text(
                                      'Patokan Harga Jual: ${CurrencyHelper.formatRupiah(d.hargaJualSatuan)}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: cs.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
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
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (pb.isHutang) ...[
                      FilledButton.icon(
                        onPressed: _showLunasiSheet,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        icon: const Icon(Icons.payments_rounded),
                        label: const Text('Lunasi Hutang Supplier'),
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (!pb.isDibatalkan) ...[
                      FilledButton.tonalIcon(
                        onPressed: _openEdit,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text('Edit Faktur Kulakan'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _showBatalDialog,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: cs.error,
                          side: BorderSide(color: cs.error),
                          minimumSize: const Size.fromHeight(48),
                        ),
                        icon: const Icon(Icons.cancel_outlined),
                        label: const Text('Batalkan / Void Faktur'),
                      ),
                      const SizedBox(height: 10),
                    ],
                    TextButton.icon(
                      onPressed: _showDeleteDialog,
                      style: TextButton.styleFrom(foregroundColor: cs.error),
                      icon: const Icon(Icons.delete_forever_outlined),
                      label: const Text('Hapus Permanen Faktur'),
                    ),
                  ],
                );

                return RefreshIndicator(
                  onRefresh: _load,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 36),
                    child: ResponsiveCenter(
                      maxWidth: isTwoCol ? 1080 : 760,
                      child: isTwoCol
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: Column(
                                    children: [
                                      infoCard,
                                      if (fotoCard != null) ...[
                                        const SizedBox(height: 14),
                                        fotoCard,
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 18),
                                Expanded(flex: 6, child: itemsAndActions),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                infoCard,
                                if (fotoCard != null) ...[
                                  const SizedBox(height: 14),
                                  fotoCard,
                                ],
                                const SizedBox(height: 14),
                                itemsAndActions,
                              ],
                            ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _kv(
    String k,
    String v, {
    bool bold = false,
    Color? valueColor,
  }) {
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
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
