import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../providers/transaksi_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/segmented_tab_bar.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/status_badge_chip.dart';
import 'detail_transaksi_screen.dart';

class TransaksiTab extends StatefulWidget {
  final int initialFilterTab;
  const TransaksiTab({super.key, this.initialFilterTab = 0});

  @override
  State<TransaksiTab> createState() => _TransaksiTabState();
}

class _TransaksiTabState extends State<TransaksiTab> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final prov = context.read<TransaksiProvider>();
      prov.setFilterTab(widget.initialFilterTab);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<TransaksiProvider>();
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Riwayat Transaksi',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: prov.fetchTransaksi,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          // Ringkasan Omzet & Piutang
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Omzet Terfilter',
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          CurrencyHelper.formatCompact(prov.totalOmzet),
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
                          'Piutang Aktif (${prov.countHutangAktif})',
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          CurrencyHelper.formatCompact(prov.totalHutangAktif),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onSubmitted: prov.setSearch,
              decoration: InputDecoration(
                hintText: 'Cari nomor nota, nama murid/ustadz, NISM...',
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
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedTabBar(
              margin: EdgeInsets.zero,
              items: const [
                SegmentedTabItem(
                  activeIcon: Icons.receipt_long_rounded,
                  inactiveIcon: Icons.receipt_long_outlined,
                  label: 'Semua',
                ),
                SegmentedTabItem(
                  activeIcon: Icons.schedule_rounded,
                  inactiveIcon: Icons.schedule_outlined,
                  label: 'Piutang',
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
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: prov.isLoading && prov.items.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: ShimmerLoadingList(count: 5),
                  )
                : prov.items.isEmpty
                ? const EmptyStateView(
                    icon: Icons.receipt_long_outlined,
                    title: 'Belum Ada Transaksi',
                    description: 'Data transaksi penjualan akan muncul di sini.',
                  )
                : RefreshIndicator(
                    onRefresh: prov.fetchTransaksi,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: prov.items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (ctx, i) {
                        final trx = prov.items[i];
                        return InkWell(
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    DetailTransaksiScreen(transaksiId: trx.id),
                              ),
                            );
                            if (context.mounted) {
                              context.read<TransaksiProvider>().fetchTransaksi();
                            }
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: GlassCard(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: trx.isDibatalkan
                                        ? cs.errorContainer
                                        : cs.primaryContainer,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    trx.isDibatalkan
                                        ? Icons.cancel_outlined
                                        : Icons.receipt_rounded,
                                    color: trx.isDibatalkan
                                        ? cs.error
                                        : cs.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        trx.namaPelanggan,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${trx.nomorNota} • ${trx.tanggalFormatted}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${trx.totalItem} item • ${trx.metodeLabel}',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      CurrencyHelper.formatRupiah(
                                        trx.totalAkhir,
                                      ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    StatusBadgeChip(
                                      label: trx.isDibatalkan
                                          ? 'Dibatalkan'
                                          : (trx.isLunas ? 'Lunas' : 'Piutang'),
                                      tone: trx.isDibatalkan
                                          ? BadgeTone.danger
                                          : (trx.isLunas
                                                ? BadgeTone.success
                                                : BadgeTone.warning),
                                      fontSize: 10,
                                    ),
                                  ],
                                ),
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
  }
}
