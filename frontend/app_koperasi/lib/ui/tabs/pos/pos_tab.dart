import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../providers/pos_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/segmented_tab_bar.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/status_badge_chip.dart';
import 'barcode_scanner_screen.dart';
import 'keranjang_checkout_sheet.dart';
import 'pilih_pelanggan_sheet.dart';
import 'widgets/katalog_item_card.dart';
import 'widgets/paket_rekomendasi_bar.dart';

class PosTab extends StatefulWidget {
  const PosTab({super.key});

  @override
  State<PosTab> createState() => _PosTabState();
}

class _PosTabState extends State<PosTab> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openScanner() async {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
    if (code != null && code.isNotEmpty && mounted) {
      await _handleBarcodeSubmit(code);
    }
  }

  Future<void> _handleBarcodeSubmit(String code) async {
    final pos = context.read<PosProvider>();
    final res = await pos.scanAndAddBarcode(code);
    if (!mounted) return;
    final isOk = res != null && res.startsWith('OK:');
    if (isOk) {
      HapticHelper.confirmSuccess();
      _searchCtrl.clear();
      pos.setSearchQuery('');
    } else {
      HapticHelper.warning();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isOk ? 'Masuk keranjang: ${res.substring(3)}' : (res ?? 'Gagal'),
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openPelangganSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const PilihPelangganSheet(),
    );
  }

  void _openCheckoutSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const KeranjangCheckoutSheet(),
    );
  }

  Widget _buildPelangganBar(BuildContext context, PosProvider pos) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: _openPelangganSheet,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: cs.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          children: [
            Icon(
              pos.jenisPelanggan == 'Murid'
                  ? Icons.school_rounded
                  : (pos.jenisPelanggan == 'Ustadz'
                        ? Icons.badge_rounded
                        : Icons.person_outline_rounded),
              color: cs.primary,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    pos.selectedPelanggan != null
                        ? '${pos.selectedPelanggan!.nama} (${pos.selectedPelanggan!.kelas})'
                        : (pos.namaPelangganUmum.isNotEmpty
                              ? pos.namaPelangganUmum
                              : 'Pelanggan Umum (Tap pilih Murid/Ustadz)'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  if (pos.selectedPelanggan != null) ...[
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (pos.selectedPelanggan!.adaTabungan)
                          StatusBadgeChip(
                            label:
                                'Tabungan ${CurrencyHelper.formatRupiah(pos.selectedPelanggan!.saldoTabungan)}',
                            tone: BadgeTone.success,
                            fontSize: 10,
                          ),
                        if (pos.selectedPelanggan!.adaHutang)
                          StatusBadgeChip(
                            label:
                                'Hutang ${CurrencyHelper.formatRupiah(pos.selectedPelanggan!.totalHutang)}',
                            tone: BadgeTone.warning,
                            fontSize: 10,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField(PosProvider pos) {
    return TextField(
      controller: _searchCtrl,
      textInputAction: TextInputAction.search,
      onChanged: pos.setSearchQuery,
      onSubmitted: (val) {
        if (val.trim().isNotEmpty) {
          _handleBarcodeSubmit(val.trim());
        }
      },
      decoration: InputDecoration(
        hintText: 'Cari barang atau scan barcode SKU...',
        prefixIcon: const Icon(Icons.search_rounded),
        isDense: true,
        suffixIcon: _searchCtrl.text.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchCtrl.clear();
                  pos.setSearchQuery('');
                },
                icon: const Icon(Icons.close_rounded),
              )
            : IconButton(
                onPressed: _openScanner,
                icon: const Icon(Icons.qr_code_scanner_rounded),
              ),
      ),
    );
  }

  Widget _buildCatalogPane(
    BuildContext context,
    PosProvider pos, {
    required bool isSplit,
    required double paneWidth,
  }) {
    final produks = pos.filteredProduks;
    final pakets = pos.filteredPakets;
    final hPad = ResponsiveLayout.horizontalPadding(paneWidth);
    final gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: isSplit ? 185 : 195,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 0.78,
    );

    return Column(
      children: [
        // 1. Header controls: side-by-side on wide panes, stacked on narrow
        if (paneWidth >= 600)
          Padding(
            padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 10),
            child: Row(
              children: [
                Expanded(flex: 5, child: _buildSearchField(pos)),
                if (!isSplit) ...[
                  const SizedBox(width: 10),
                  Expanded(flex: 4, child: _buildPelangganBar(context, pos)),
                ],
              ],
            ),
          )
        else ...[
          if (!isSplit)
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 10),
              child: _buildPelangganBar(context, pos),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(hPad, isSplit ? 4 : 0, hPad, 10),
            child: _buildSearchField(pos),
          ),
        ],

        // 2. Smart Rekomendasi Paket Kelas Murid
        if (pos.selectedPelanggan != null && pos.paketRekomendasi.isNotEmpty)
          PaketRekomendasiBar(
            levelNama: pos.selectedPelanggan!.levelNama ?? '-',
            pakets: pos.paketRekomendasi,
            onAddPaket: (pkt) {
              HapticHelper.light();
              final err = pos.addPaketToCart(pkt);
              if (err != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(err)),
                );
              }
            },
          ),

        // 3. Segmented Tab (Semua | Produk | Paket) & Chip Kategori
        Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad),
          child: SegmentedTabBar(
            margin: EdgeInsets.zero,
            items: const [
              SegmentedTabItem(
                activeIcon: Icons.grid_view_rounded,
                inactiveIcon: Icons.grid_view_outlined,
                label: 'Semua',
              ),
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
            ],
            selectedIndex: pos.itemTypeTab,
            onTabChanged: (idx) {
              HapticHelper.segmentTick();
              pos.setItemTypeTab(idx);
            },
          ),
        ),
        if (pos.itemTypeTab != 2 && pos.kategoris.isNotEmpty)
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 4),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: const Text('Semua Kategori'),
                    selected: pos.selectedKategoriId == null,
                    onSelected: (_) => pos.setSelectedKategori(null),
                  ),
                ),
                ...pos.kategoris.map(
                  (k) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(k.namaKategori),
                      selected: pos.selectedKategoriId == k.id,
                      onSelected: (_) => pos.setSelectedKategori(k.id),
                    ),
                  ),
                ),
              ],
            ),
          ),

        // 4. Grid Katalog Produk & Paket (adaptive column count)
        Expanded(
          child: pos.isLoadingKatalog && produks.isEmpty && pakets.isEmpty
              ? Padding(
                  padding: EdgeInsets.all(hPad),
                  child: const ShimmerLoadingList(count: 4),
                )
              : (produks.isEmpty && pakets.isEmpty)
              ? const EmptyStateView(
                  icon: Icons.inventory_2_outlined,
                  title: 'Item Tidak Ditemukan',
                  description:
                      'Coba ubah kata kunci pencarian atau filter kategori.',
                )
              : RefreshIndicator(
                  onRefresh: pos.fetchKatalog,
                  child: CustomScrollView(
                    slivers: [
                      if (pakets.isNotEmpty) ...[
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 8),
                          sliver: SliverToBoxAdapter(
                            child: Text(
                              'Paket Bundling (${pakets.length})',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          sliver: SliverGrid(
                            delegate: SliverChildBuilderDelegate(
                              (ctx, i) {
                                final pkt = pakets[i];
                                return KatalogItemCard(
                                  title: pkt.namaPaket,
                                  subtitle:
                                      '${pkt.levelNama} • ${pkt.itemsCount} item',
                                  price: pkt.hargaPaket,
                                  stock: pkt.stokTersedia,
                                  unit: 'paket',
                                  imageUrl: pkt.fotoUrl,
                                  isPaket: true,
                                  qtyInCart: pos.qtyInCart(
                                    'Paket_Bundling',
                                    pkt.id,
                                  ),
                                  onTap: () {
                                    HapticHelper.light();
                                    final err = pos.addPaketToCart(pkt);
                                    if (err != null) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(content: Text(err)),
                                      );
                                    }
                                  },
                                );
                              },
                              childCount: pakets.length,
                            ),
                            gridDelegate: gridDelegate,
                          ),
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 12)),
                      ],
                      if (produks.isNotEmpty) ...[
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 8),
                          sliver: SliverToBoxAdapter(
                            child: Text(
                              'Produk Ritel (${produks.length})',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            hPad,
                            0,
                            hPad,
                            (!isSplit && pos.cart.isNotEmpty) ? 92 : 24,
                          ),
                          sliver: SliverGrid(
                            delegate: SliverChildBuilderDelegate(
                              (ctx, i) {
                                final p = produks[i];
                                return KatalogItemCard(
                                  title: p.namaProduk,
                                  subtitle: '${p.kategori} • ${p.kodeProduk}',
                                  price: p.hargaJual,
                                  stock: p.stok,
                                  unit: p.satuan,
                                  imageUrl: p.fotoUrl,
                                  qtyInCart: pos.qtyInCart('Produk', p.id),
                                  onTap: () {
                                    HapticHelper.light();
                                    final err = pos.addProdukToCart(p);
                                    if (err != null) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(content: Text(err)),
                                      );
                                    }
                                  },
                                );
                              },
                              childCount: produks.length,
                            ),
                            gridDelegate: gridDelegate,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final cs = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Inside MainNavigationShell (after rail), 740dp+ allows split-pane POS
        final isSplit = constraints.maxWidth >= 740;
        final sidebarWidth = constraints.maxWidth >= 1060 ? 390.0 : 340.0;
        final catalogWidth = isSplit
            ? (constraints.maxWidth - sidebarWidth - 1)
            : constraints.maxWidth;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Kasir POS Koperasi',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              if (isSplit && pos.selectedPelanggan != null)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Center(
                    child: Wrap(
                      spacing: 6,
                      children: [
                        if (pos.selectedPelanggan!.adaTabungan)
                          StatusBadgeChip(
                            label:
                                'Tabungan ${CurrencyHelper.formatRupiah(pos.selectedPelanggan!.saldoTabungan)}',
                            tone: BadgeTone.success,
                            fontSize: 11,
                          ),
                        if (pos.selectedPelanggan!.adaHutang)
                          StatusBadgeChip(
                            label:
                                'Hutang ${CurrencyHelper.formatRupiah(pos.selectedPelanggan!.totalHutang)}',
                            tone: BadgeTone.warning,
                            fontSize: 11,
                          ),
                      ],
                    ),
                  ),
                ),
              IconButton(
                tooltip: 'Muat Ulang Katalog',
                onPressed: () => pos.fetchKatalog(),
                icon: const Icon(Icons.refresh_rounded),
              ),
              IconButton.filledTonal(
                tooltip: 'Scan Barcode',
                onPressed: _openScanner,
                icon: const Icon(Icons.qr_code_scanner_rounded),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: isSplit
              ? Row(
                  children: [
                    Expanded(
                      child: _buildCatalogPane(
                        context,
                        pos,
                        isSplit: true,
                        paneWidth: catalogWidth,
                      ),
                    ),
                    VerticalDivider(
                      thickness: 1,
                      width: 1,
                      color: cs.outlineVariant.withValues(alpha: 0.45),
                    ),
                    SizedBox(
                      width: sidebarWidth,
                      child: Material(
                        color: cs.surfaceContainerLowest,
                        child: PosCartPanel(
                          isSidebar: true,
                          onTapPelanggan: _openPelangganSheet,
                        ),
                      ),
                    ),
                  ],
                )
              : _buildCatalogPane(
                  context,
                  pos,
                  isSplit: false,
                  paneWidth: catalogWidth,
                ),
          bottomSheet: (isSplit || pos.cart.isEmpty)
              ? null
              : SafeArea(
                  top: false,
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                        child: FilledButton(
                          onPressed: _openCheckoutSheet,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(56),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${pos.totalQty} Item',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  CurrencyHelper.formatRupiah(pos.totalAkhir),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const Text(
                                'Bayar',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.arrow_forward_rounded, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
