import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/produk_koperasi_model.dart';
import '../../../providers/dashboard_provider.dart';
import '../../../providers/pos_provider.dart';
import '../../../providers/produk_provider.dart';
import '../../../providers/stok_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/segmented_tab_bar.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/status_badge_chip.dart';
import 'form_produk_screen.dart';
import 'kategori_screen.dart';
import 'pembelian_screen.dart';

class InventarisTab extends StatefulWidget {
  final int initialSubTab;
  const InventarisTab({super.key, this.initialSubTab = 0});

  @override
  State<InventarisTab> createState() => _InventarisTabState();
}

class _InventarisTabState extends State<InventarisTab> {
  late int _subTab;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _subTab = widget.initialSubTab;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProdukProvider>().fetchAll();
      context.read<StokProvider>().fetchMutasi();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showRestockSheet(ProdukKoperasiModel p) async {
    final qtyCtrl = TextEditingController(text: '10');
    final hargaCtrl = TextEditingController(
      text: p.hargaBeli.round().toString(),
    );
    final ketCtrl = TextEditingController(text: 'Restock cepat dari mobile POS');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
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
              'Restock: ${p.namaProduk}',
              style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text('Stok saat ini: ${p.stok} ${p.satuan}'),
            const SizedBox(height: 12),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Jumlah Tambah Stok (${p.satuan})',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: hargaCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga Beli / HPP Baru (Rp)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: ketCtrl,
              decoration: const InputDecoration(labelText: 'Keterangan'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
                if (qty <= 0 || ketCtrl.text.trim().isEmpty) return;
                final msg = await context.read<StokProvider>().submitRestock(
                  produkId: p.id,
                  jumlah: qty,
                  hargaBeli: CurrencyHelper.parseInput(hargaCtrl.text),
                  keterangan: ketCtrl.text.trim(),
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (msg != null && mounted) {
                  HapticHelper.confirmSuccess();
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(msg)));
                  context.read<ProdukProvider>().fetchProduks();
                  context.read<PosProvider>().fetchKatalog();
                  context.read<DashboardProvider>().fetchDashboard();
                }
              },
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Simpan Stok Masuk'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showOpnameSheet(ProdukKoperasiModel p) async {
    final fisikCtrl = TextEditingController(text: p.stok.toString());
    final alasanCtrl = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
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
              'Stock Opname: ${p.namaProduk}',
              style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text('Stok sistem saat ini: ${p.stok} ${p.satuan}'),
            const SizedBox(height: 12),
            TextField(
              controller: fisikCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Stok Fisik Aktual (${p.satuan})',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: alasanCtrl,
              decoration: const InputDecoration(
                labelText: 'Alasan Penyesuaian (Wajib)',
                hintText: 'Contoh: Hasil hitung fisik akhir bulan',
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                final fisik = int.tryParse(fisikCtrl.text.trim());
                if (fisik == null ||
                    fisik < 0 ||
                    alasanCtrl.text.trim().isEmpty) {
                  return;
                }
                final msg = await context.read<StokProvider>().submitOpname(
                  produkId: p.id,
                  stokFisik: fisik,
                  keterangan: alasanCtrl.text.trim(),
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (msg != null && mounted) {
                  HapticHelper.confirmSuccess();
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(msg)));
                  context.read<ProdukProvider>().fetchProduks();
                  context.read<PosProvider>().fetchKatalog();
                  context.read<DashboardProvider>().fetchDashboard();
                }
              },
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Simpan Stock Opname'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prodProv = context.watch<ProdukProvider>();
    final stokProv = context.watch<StokProvider>();
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Inventaris & Stok',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const KategoriScreen()),
              );
              if (context.mounted) {
                context.read<ProdukProvider>().fetchAll();
              }
            },
            icon: const Icon(Icons.category_outlined, size: 18),
            label: const Text('Kategori'),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PembelianScreen()),
              );
            },
            icon: const Icon(Icons.local_shipping_outlined, size: 18),
            label: const Text('Kulakan'),
          ),
        ],
      ),
      floatingActionButton: _subTab == 0
          ? FloatingActionButton.extended(
              onPressed: () async {
                final saved = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => const FormProdukScreen()),
                );
                if (saved == true && context.mounted) {
                  context.read<ProdukProvider>().fetchAll();
                  context.read<PosProvider>().fetchKatalog();
                }
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Produk Baru'),
            )
          : null,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          final hPad = ResponsiveLayout.horizontalPadding(maxWidth);
          final isWideToolbar = maxWidth >= 740;
          final effectiveWidth = maxWidth.clamp(0.0, 1240.0);
          final columns = ResponsiveLayout.gridColumns(
            effectiveWidth - hPad * 2,
            minCardWidth: 340,
            maxColumns: 3,
          );

          final segmented = SegmentedTabBar(
            margin: EdgeInsets.zero,
            items: const [
              SegmentedTabItem(
                activeIcon: Icons.shopping_bag_rounded,
                inactiveIcon: Icons.shopping_bag_outlined,
                label: 'Produk',
              ),
              SegmentedTabItem(
                activeIcon: Icons.inventory_2_rounded,
                inactiveIcon: Icons.inventory_2_outlined,
                label: 'Paket',
              ),
              SegmentedTabItem(
                activeIcon: Icons.swap_horiz_rounded,
                inactiveIcon: Icons.swap_horiz_outlined,
                label: 'Mutasi',
              ),
            ],
            selectedIndex: _subTab,
            onTabChanged: (idx) {
              HapticHelper.segmentTick();
              setState(() => _subTab = idx);
              if (idx == 2) context.read<StokProvider>().fetchMutasi();
            },
          );

          final searchRow = Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  onSubmitted: (v) => prodProv.setFilter(search: v),
                  decoration: const InputDecoration(
                    hintText: 'Cari nama / SKU produk...',
                    prefixIcon: Icon(Icons.search_rounded),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Menipis'),
                selected: prodProv.onlyStokMenipis,
                onSelected: (val) => prodProv.setFilter(onlyStokMenipis: val),
              ),
            ],
          );

          return ResponsiveCenter(
            maxWidth: 1240,
            child: Column(
              children: [
                if (isWideToolbar && _subTab == 0)
                  Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 10),
                    child: Row(
                      children: [
                        SizedBox(width: 340, child: segmented),
                        const SizedBox(width: 14),
                        Expanded(child: searchRow),
                      ],
                    ),
                  )
                else ...[
                  Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 10),
                    child: isWideToolbar
                        ? Align(
                            alignment: Alignment.centerLeft,
                            child: SizedBox(width: 360, child: segmented),
                          )
                        : segmented,
                  ),
                  if (_subTab == 0)
                    Padding(
                      padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 8),
                      child: searchRow,
                    ),
                ],
                if (_subTab == 0) ...[
                  Expanded(
                    child: prodProv.isLoading && prodProv.produks.isEmpty
                        ? Padding(
                            padding: EdgeInsets.all(hPad),
                            child: const ShimmerLoadingList(count: 5),
                          )
                        : prodProv.produks.isEmpty
                        ? const EmptyStateView(
                            icon: Icons.inventory_2_outlined,
                            title: 'Belum Ada Produk',
                            description:
                                'Tambahkan katalog produk koperasi di sini.',
                          )
                        : RefreshIndicator(
                            onRefresh: prodProv.fetchAll,
                            child: ResponsiveMultiColumnList(
                              columns: columns,
                              padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 88),
                              itemCount: prodProv.produks.length,
                              itemBuilder: (ctx, i) {
                                final p = prodProv.produks[i];
                                return GlassCard(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  p.namaProduk,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                Text(
                                                  '${p.kodeProduk} • ${p.kategori}',
                                                  style: TextStyle(
                                                    fontSize: 11.5,
                                                    color: cs.onSurfaceVariant,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          StatusBadgeChip(
                                            label: 'Stok ${p.stok} ${p.satuan}',
                                            tone: p.stok <= 0
                                                ? BadgeTone.danger
                                                : (p.isStokMenipis
                                                      ? BadgeTone.warning
                                                      : BadgeTone.success),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'Modal: ${CurrencyHelper.formatRupiah(p.hargaBeli)}  •  Jual: ${CurrencyHelper.formatRupiah(p.hargaJual)}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          if (!p.isAktif)
                                            const StatusBadgeChip(
                                              label: 'Nonaktif',
                                              tone: BadgeTone.neutral,
                                              fontSize: 10,
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        children: [
                                          ActionChip(
                                            avatar: const Icon(
                                              Icons.add_box_outlined,
                                              size: 16,
                                            ),
                                            label: const Text('Restock'),
                                            onPressed: () =>
                                                _showRestockSheet(p),
                                          ),
                                          ActionChip(
                                            avatar: const Icon(
                                              Icons.fact_check_outlined,
                                              size: 16,
                                            ),
                                            label: const Text('Opname'),
                                            onPressed: () =>
                                                _showOpnameSheet(p),
                                          ),
                                          ActionChip(
                                            avatar: const Icon(
                                              Icons.edit_outlined,
                                              size: 16,
                                            ),
                                            label: const Text('Edit'),
                                            onPressed: () async {
                                              final saved =
                                                  await Navigator.push<bool>(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          FormProdukScreen(
                                                            produk: p,
                                                          ),
                                                    ),
                                                  );
                                              if (saved == true &&
                                                  context.mounted) {
                                                context
                                                    .read<ProdukProvider>()
                                                    .fetchAll();
                                                context
                                                    .read<PosProvider>()
                                                    .fetchKatalog();
                                              }
                                            },
                                          ),
                                          ActionChip(
                                            label: Text(
                                              p.isAktif
                                                  ? 'Nonaktifkan'
                                                  : 'Aktifkan',
                                            ),
                                            onPressed: () =>
                                                prodProv.toggleStatus(p.id),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ] else if (_subTab == 1) ...[
                  Expanded(
                    child: prodProv.pakets.isEmpty
                        ? const EmptyStateView(
                            icon: Icons.collections_bookmark_outlined,
                            title: 'Belum Ada Paket Bundling',
                            description:
                                'Paket bundling kitab/seragam dapat diatur di Web Admin.',
                          )
                        : RefreshIndicator(
                            onRefresh: prodProv.fetchPakets,
                            child: ResponsiveMultiColumnList(
                              columns: columns,
                              padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 24),
                              itemCount: prodProv.pakets.length,
                              itemBuilder: (ctx, i) {
                                final pkt = prodProv.pakets[i];
                                return GlassCard(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              pkt.namaPaket,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                          StatusBadgeChip(
                                            label:
                                                'Tersedia ${pkt.stokTersedia}',
                                            tone: pkt.stokTersedia > 0
                                                ? BadgeTone.success
                                                : BadgeTone.danger,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${pkt.kodePaket} • ${pkt.levelNama} • ${CurrencyHelper.formatRupiah(pkt.hargaPaket)}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: cs.onSurfaceVariant,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (pkt.items.isNotEmpty) ...[
                                        const Divider(height: 16),
                                        ...pkt.items.map(
                                          (it) => Text(
                                            '• ${it.namaProduk} (${it.jumlah} ${it.satuan}) — Stok: ${it.stokSaatIni}',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ] else ...[
                  Expanded(
                    child: stokProv.isLoading && stokProv.mutasis.isEmpty
                        ? Padding(
                            padding: EdgeInsets.all(hPad),
                            child: const ShimmerLoadingList(count: 5),
                          )
                        : stokProv.mutasis.isEmpty
                        ? const EmptyStateView(
                            icon: Icons.swap_horiz_rounded,
                            title: 'Belum Ada Mutasi Stok',
                            description:
                                'Riwayat keluar masuk barang akan tercatat di sini.',
                          )
                        : RefreshIndicator(
                            onRefresh: stokProv.fetchMutasi,
                            child: ResponsiveMultiColumnList(
                              columns: columns > 2 ? 2 : columns,
                              padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 24),
                              rowSpacing: 8,
                              itemCount: stokProv.mutasis.length,
                              itemBuilder: (ctx, i) {
                                final m = stokProv.mutasis[i];
                                return GlassCard(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              m.namaProduk,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 13.5,
                                              ),
                                            ),
                                            Text(
                                              '${m.jenisLabel} • ${m.referensi ?? '-'}',
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: cs.onSurfaceVariant,
                                              ),
                                            ),
                                            if (m.keterangan != null)
                                              Text(
                                                m.keterangan!,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: cs.onSurfaceVariant,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          StatusBadgeChip(
                                            label: m.isMasuk
                                                ? '+${m.jumlah}'
                                                : '${m.jumlah}',
                                            tone: m.isMasuk
                                                ? BadgeTone.success
                                                : BadgeTone.danger,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${m.stokSebelum} -> ${m.stokSesudah}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
