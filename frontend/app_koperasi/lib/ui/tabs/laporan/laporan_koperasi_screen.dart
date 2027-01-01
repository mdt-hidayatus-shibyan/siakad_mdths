import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../providers/laporan_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/segmented_tab_bar.dart';
import '../../widgets/shimmer_loading.dart';

class LaporanKoperasiScreen extends StatefulWidget {
  const LaporanKoperasiScreen({super.key});

  @override
  State<LaporanKoperasiScreen> createState() => _LaporanKoperasiScreenState();
}

class _LaporanKoperasiScreenState extends State<LaporanKoperasiScreen> {
  int _periodeIdx = 1; // 0: Hari Ini, 1: Bulan Ini

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<LaporanProvider>().fetchLaporan(periodeType: 'bulan');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<LaporanProvider>();
    final lap = prov.laporan;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Laporan Laba Rugi Koperasi',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final hPad = ResponsiveLayout.horizontalPadding(constraints.maxWidth);
          final isTwoCol = constraints.maxWidth >= 780;

          final ringkasanCard = lap == null
              ? const SizedBox.shrink()
              : GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lap.judulPeriode,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      const Divider(height: 20),
                      _row('Total Transaksi', '${lap.totalTrx} Nota'),
                      _row('Item Terjual', '${lap.totalItemTerjual} Item'),
                      _row(
                        'Omzet Bersih',
                        CurrencyHelper.formatRupiah(lap.totalOmzet),
                      ),
                      _row(
                        'Total Modal (HPP)',
                        CurrencyHelper.formatRupiah(lap.totalHpp),
                      ),
                      _row(
                        'Total Diskon',
                        CurrencyHelper.formatRupiah(lap.totalDiskon),
                      ),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Laba Kotor',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            CurrencyHelper.formatRupiah(lap.totalLabaKotor),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: cs.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );

          final metodeCard = lap == null
              ? const SizedBox.shrink()
              : GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Rekap Metode Pembayaran',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...lap.rekapMetode.entries.map(
                        (e) => _row(
                          e.key.replaceAll('_', ' '),
                          CurrencyHelper.formatRupiah(e.value),
                        ),
                      ),
                    ],
                  ),
                );

          final topItemCard = lap == null
              ? const SizedBox.shrink()
              : GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Top 10 Produk / Paket Terlaris',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (lap.topItem.isEmpty)
                        Text(
                          'Belum ada item terjual pada periode ini.',
                          style: TextStyle(color: cs.onSurfaceVariant),
                        )
                      else
                        ...lap.topItem.asMap().entries.map((entry) {
                          final idx = entry.key + 1;
                          final it = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 13,
                                  backgroundColor: cs.primaryContainer,
                                  child: Text(
                                    '$idx',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: cs.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        it.namaItem,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                      Text(
                                        '${it.totalQty} ${it.satuan} terjual',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  CurrencyHelper.formatRupiah(it.totalOmzet),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                );

          return ResponsiveCenter(
            maxWidth: 1120,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 12),
                  child: Align(
                    alignment: isTwoCol
                        ? Alignment.centerLeft
                        : Alignment.center,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isTwoCol ? 360 : double.infinity,
                      ),
                      child: SegmentedTabBar(
                        margin: EdgeInsets.zero,
                        items: const [
                          SegmentedTabItem(
                            activeIcon: Icons.today_rounded,
                            inactiveIcon: Icons.today_outlined,
                            label: 'Hari Ini',
                          ),
                          SegmentedTabItem(
                            activeIcon: Icons.calendar_month_rounded,
                            inactiveIcon: Icons.calendar_month_outlined,
                            label: 'Bulan Ini',
                          ),
                        ],
                        selectedIndex: _periodeIdx,
                        onTabChanged: (idx) {
                          HapticHelper.segmentTick();
                          setState(() => _periodeIdx = idx);
                          prov.fetchLaporan(
                            periodeType: idx == 0 ? 'hari' : 'bulan',
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: prov.isLoading && lap == null
                      ? Padding(
                          padding: EdgeInsets.all(hPad),
                          child: const ShimmerLoadingList(count: 4),
                        )
                      : lap == null
                      ? Center(
                          child: Text(
                            prov.errorMessage ?? 'Data laporan belum tersedia.',
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: () => prov.fetchLaporan(),
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 32),
                            child: isTwoCol
                                ? Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        flex: 5,
                                        child: Column(
                                          children: [
                                            ringkasanCard,
                                            const SizedBox(height: 14),
                                            metodeCard,
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(flex: 6, child: topItemCard),
                                    ],
                                  )
                                : Column(
                                    children: [
                                      ringkasanCard,
                                      const SizedBox(height: 14),
                                      metodeCard,
                                      const SizedBox(height: 14),
                                      topItemCard,
                                    ],
                                  ),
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

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13)),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
