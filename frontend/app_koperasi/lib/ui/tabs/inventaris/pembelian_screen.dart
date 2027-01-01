import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/pembelian_koperasi_model.dart';
import '../../../providers/pembelian_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/segmented_tab_bar.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/status_badge_chip.dart';
import 'detail_pembelian_screen.dart';
import 'form_pembelian_screen.dart';

class PembelianScreen extends StatefulWidget {
  const PembelianScreen({super.key});

  @override
  State<PembelianScreen> createState() => _PembelianScreenState();
}

class _PembelianScreenState extends State<PembelianScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PembelianProvider>().fetchList();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openCreateForm() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const FormPembelianScreen()),
    );
    if (saved == true && mounted) {
      context.read<PembelianProvider>().fetchList();
    }
  }

  Future<void> _openDetail(int id) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPembelianScreen(pembelianId: id),
      ),
    );
    if (mounted) {
      context.read<PembelianProvider>().fetchList();
    }
  }

  Future<void> _lunasiSupplier(PembelianKoperasiModel pb) async {
    String metode = 'Tunai_Kas';
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text('Lunasi Hutang ${pb.supplier}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sisa hutang: ${CurrencyHelper.formatRupiah(pb.sisaHutang)}',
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
                onChanged: (v) => setDlgState(() => metode = v ?? 'Tunai_Kas'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final msg = await context.read<PembelianProvider>().lunasi(
                  id: pb.id,
                  metodePelunasan: metode,
                  nominalBayar: pb.sisaHutang,
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (msg != null && mounted) {
                  HapticHelper.confirmSuccess();
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(msg)));
                }
              },
              child: const Text('Lunasi'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PembelianProvider>();
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kulakan / Pembelian Supplier',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: () => prov.fetchList(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateForm,
        icon: const Icon(Icons.add_shopping_cart_rounded),
        label: const Text('Kulakan Baru'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          final hPad = ResponsiveLayout.horizontalPadding(maxWidth);
          final isWide = maxWidth >= 740;
          final effectiveWidth = maxWidth.clamp(0.0, 1200.0);
          final columns = ResponsiveLayout.gridColumns(
            effectiveWidth - hPad * 2,
            minCardWidth: 360,
            maxColumns: 3,
          );

          final searchField = TextField(
            controller: _searchCtrl,
            textInputAction: TextInputAction.search,
            onSubmitted: prov.setSearch,
            decoration: InputDecoration(
              hintText: 'Cari supplier, no. faktur internal/supplier...',
              prefixIcon: const Icon(Icons.search_rounded),
              isDense: true,
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchCtrl.clear();
                        prov.setSearch('');
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
            ),
          );

          final filterBar = SegmentedTabBar(
            margin: EdgeInsets.zero,
            items: const [
              SegmentedTabItem(
                activeIcon: Icons.local_shipping_rounded,
                inactiveIcon: Icons.local_shipping_outlined,
                label: 'Semua',
              ),
              SegmentedTabItem(
                activeIcon: Icons.schedule_rounded,
                inactiveIcon: Icons.schedule_outlined,
                label: 'Hutang',
              ),
              SegmentedTabItem(
                activeIcon: Icons.cancel_rounded,
                inactiveIcon: Icons.cancel_outlined,
                label: 'Batal',
              ),
            ],
            selectedIndex: prov.filterTab,
            onTabChanged: (idx) {
              HapticHelper.segmentTick();
              prov.setFilterTab(idx);
            },
          );

          return ResponsiveCenter(
            maxWidth: 1200,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Kulakan Bulan Ini',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                CurrencyHelper.formatCompact(
                                  prov.totalBelanjaBulanIni,
                                ),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: cs.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hutang Supplier (${prov.countHutangSupplier})',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                CurrencyHelper.formatCompact(
                                  prov.totalHutangSupplier,
                                ),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFF59E0B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isWide)
                  Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 10),
                    child: Row(
                      children: [
                        Expanded(flex: 5, child: searchField),
                        const SizedBox(width: 12),
                        SizedBox(width: 340, child: filterBar),
                      ],
                    ),
                  )
                else ...[
                  Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 10),
                    child: searchField,
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 10),
                    child: filterBar,
                  ),
                ],
                Expanded(
                  child: prov.isLoading && prov.items.isEmpty
                      ? Padding(
                          padding: EdgeInsets.all(hPad),
                          child: const ShimmerLoadingList(count: 4),
                        )
                      : prov.items.isEmpty
                      ? const EmptyStateView(
                          icon: Icons.local_shipping_outlined,
                          title: 'Belum Ada Faktur Kulakan',
                          description:
                              'Tekan tombol "Kulakan Baru" untuk mencatat pembelian dari supplier.',
                        )
                      : RefreshIndicator(
                          onRefresh: prov.fetchList,
                          child: ResponsiveMultiColumnList(
                            columns: columns,
                            padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 88),
                            itemCount: prov.items.length,
                            itemBuilder: (ctx, i) {
                              final pb = prov.items[i];
                              return InkWell(
                                onTap: () => _openDetail(pb.id),
                                borderRadius: BorderRadius.circular(20),
                                child: GlassCard(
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
                                              pb.supplier,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                          StatusBadgeChip(
                                            label: pb.isDibatalkan
                                                ? 'Batal'
                                                : (pb.isHutang
                                                      ? 'Hutang Tempo'
                                                      : 'Lunas'),
                                            tone: pb.isDibatalkan
                                                ? BadgeTone.danger
                                                : (pb.isHutang
                                                      ? BadgeTone.warning
                                                      : BadgeTone.success),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${pb.nomorFaktur} • ${pb.tanggalFormatted}',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${pb.totalItem} item • ${CurrencyHelper.formatRupiah(pb.grandTotal)} • ${pb.metodeLabel}',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      if (pb.isHutang) ...[
                                        const SizedBox(height: 8),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Sisa: ${CurrencyHelper.formatRupiah(pb.sisaHutang)}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFFB45309),
                                              ),
                                            ),
                                            FilledButton.tonal(
                                              onPressed: () =>
                                                  _lunasiSupplier(pb),
                                              child: const Text('Lunasi'),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
