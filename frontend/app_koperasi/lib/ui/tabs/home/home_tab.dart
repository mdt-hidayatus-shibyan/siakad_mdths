import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/dashboard_provider.dart';
import '../../../providers/pos_provider.dart';
import '../../../providers/printer_provider.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/signal_indicator_widget.dart';
import '../../widgets/status_badge_chip.dart';
import '../akun/pengaturan_printer_screen.dart';
import '../inventaris/pembelian_screen.dart';
import '../laporan/laporan_koperasi_screen.dart';
import '../pos/barcode_scanner_screen.dart';
import '../transaksi/detail_transaksi_screen.dart';

class HomeTab extends StatelessWidget {
  final VoidCallback onOpenPos;
  final VoidCallback onOpenPiutang;
  final void Function({int subTab}) onOpenInventaris;

  const HomeTab({
    super.key,
    required this.onOpenPos,
    required this.onOpenPiutang,
    required this.onOpenInventaris,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final user = context.watch<AuthProvider>().user;
    final dashboard = context.watch<DashboardProvider>();
    final printer = context.watch<PrinterProvider>();

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          final isWide = maxWidth >= 820;
          final isMedium = maxWidth >= 600;
          final hPad = ResponsiveLayout.horizontalPadding(maxWidth);

          return RefreshIndicator(
            onRefresh: () => context.read<DashboardProvider>().fetchDashboard(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  pinned: true,
                  expandedHeight: 0,
                  titleSpacing: hPad,
                  title: Row(
                    children: [
                      AppAvatar(
                        imageUrl: user?.photo,
                        name: user?.name ?? 'Petugas Koperasi',
                        radius: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.name ?? 'Petugas Koperasi',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Petugas Koperasi • ${user?.tahunPelajaran ?? ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      tooltip: printer.isConnected
                          ? 'Printer Terhubung (${printer.connectedName})'
                          : 'Pengaturan Printer Thermal',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PengaturanPrinterScreen(),
                          ),
                        );
                      },
                      icon: Icon(
                        Icons.print_rounded,
                        color: printer.isConnected
                            ? const Color(0xFF10B981)
                            : cs.onSurfaceVariant,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: SignalIndicatorWidget(),
                    ),
                  ],
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 28),
                  sliver: SliverToBoxAdapter(
                    child: ResponsiveCenter(
                      maxWidth: 1200,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (dashboard.isLoading && dashboard.data == null)
                            const ShimmerLoadingList(count: 4)
                          else if (dashboard.errorMessage != null &&
                              dashboard.data == null)
                            GlassCard(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.cloud_off_rounded,
                                    size: 40,
                                    color: cs.error,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    dashboard.errorMessage!,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 12),
                                  FilledButton.tonal(
                                    onPressed: () => context
                                        .read<DashboardProvider>()
                                        .fetchDashboard(),
                                    child: const Text('Muat Ulang'),
                                  ),
                                ],
                              ),
                            )
                          else if (isWide) ...[
                            // Wide Tablet Dashboard Layout
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: _buildHeroOmzetCard(context, dashboard),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  flex: 4,
                                  child: _buildQuickMenuCardGrid(context),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _buildMetricsRow(context, dashboard, isFourCol: true),
                            const SizedBox(height: 20),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 6,
                                  child: _buildTransaksiTerbaruSection(
                                    context,
                                    dashboard,
                                  ),
                                ),
                                if (dashboard.data?.stokMenipis.isNotEmpty ??
                                    false) ...[
                                  const SizedBox(width: 16),
                                  Expanded(
                                    flex: 4,
                                    child: _buildStokMenipisVerticalSection(
                                      context,
                                      dashboard,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ] else ...[
                            // Phone & Portrait Tablet Layout
                            _buildHeroOmzetCard(context, dashboard),
                            const SizedBox(height: 12),
                            _buildMetricsRow(
                              context,
                              dashboard,
                              isFourCol: isMedium,
                            ),
                            const SizedBox(height: 18),
                            _buildQuickMenu(context),
                            if (dashboard.data?.stokMenipis.isNotEmpty ??
                                false) ...[
                              const SizedBox(height: 20),
                              _buildStokMenipisSection(context, dashboard),
                            ],
                            const SizedBox(height: 20),
                            _buildTransaksiTerbaruSection(context, dashboard),
                          ],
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

  Widget _buildHeroOmzetCard(BuildContext context, DashboardProvider dash) {
    final d = dash.data;
    final cs = Theme.of(context).colorScheme;

    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Omzet Hari Ini',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  CurrencyHelper.formatRupiah(d?.omzetHariIni ?? 0),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: cs.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    StatusBadgeChip(
                      label: '${d?.trxHariIni ?? 0} Transaksi',
                      tone: BadgeTone.info,
                    ),
                    StatusBadgeChip(
                      label:
                          'Laba ${CurrencyHelper.formatCompact(d?.labaHariIni ?? 0)}',
                      tone: BadgeTone.success,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FilledButton.icon(
            onPressed: () {
              HapticHelper.light();
              onOpenPos();
            },
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            icon: const Icon(Icons.point_of_sale_rounded, size: 20),
            label: const Text(
              'Kasir',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsRow(
    BuildContext context,
    DashboardProvider dash, {
    required bool isFourCol,
  }) {
    final d = dash.data;
    final cs = Theme.of(context).colorScheme;

    final tiles = [
      _MetricTile(
        title: 'Omzet Bulan Ini',
        value: CurrencyHelper.formatCompact(d?.omzetBulanIni ?? 0),
        subtitle: '${d?.trxBulanIni ?? 0} nota selesai',
        icon: Icons.trending_up_rounded,
        color: cs.primary,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const LaporanKoperasiScreen(),
            ),
          );
        },
      ),
      _MetricTile(
        title: 'Piutang Aktif',
        value: CurrencyHelper.formatCompact(d?.totalHutangAktif ?? 0),
        subtitle: '${d?.countHutangAktif ?? 0} belum lunas',
        icon: Icons.account_balance_wallet_outlined,
        color: const Color(0xFFF59E0B),
        onTap: onOpenPiutang,
      ),
      _MetricTile(
        title: 'Produk & Paket',
        value: '${d?.totalProdukAktif ?? 0} / ${d?.totalPaket ?? 0}',
        subtitle: 'Produk aktif & paket',
        icon: Icons.inventory_2_outlined,
        color: const Color(0xFF0284C7),
        onTap: () => onOpenInventaris(subTab: 0),
      ),
      _MetricTile(
        title: 'Stok Menipis',
        value: '${d?.stokMenipisCount ?? 0} Item',
        subtitle: 'Perlu segera restock',
        icon: Icons.warning_amber_rounded,
        color: (d?.stokMenipisCount ?? 0) > 0
            ? const Color(0xFFDC2626)
            : const Color(0xFF10B981),
        onTap: () => onOpenInventaris(subTab: 0),
      ),
    ];

    if (isFourCol) {
      return Row(
        children: [
          for (int i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: tiles[i]),
          ],
        ],
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: tiles[0]),
            const SizedBox(width: 10),
            Expanded(child: tiles[1]),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: tiles[2]),
            const SizedBox(width: 10),
            Expanded(child: tiles[3]),
          ],
        ),
      ],
    );
  }

  List<(String, IconData, Color, VoidCallback)> _quickMenuItems(
    BuildContext context,
  ) {
    final cs = Theme.of(context).colorScheme;
    return [
      (
        'Kasir POS',
        Icons.point_of_sale_rounded,
        cs.primary,
        onOpenPos,
      ),
      (
        'Scan Barcode',
        Icons.qr_code_scanner_rounded,
        const Color(0xFF0284C7),
        () async {
          final code = await Navigator.push<String>(
            context,
            MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
          );
          if (code != null && code.isNotEmpty && context.mounted) {
            final res = await context.read<PosProvider>().scanAndAddBarcode(
              code,
            );
            if (!context.mounted) return;
            final isOk = res != null && res.startsWith('OK:');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  isOk
                      ? 'Ditambahkan ke keranjang: ${res.substring(3)}'
                      : (res ?? 'Barcode tidak ditemukan.'),
                ),
                behavior: SnackBarBehavior.floating,
              ),
            );
            if (isOk) onOpenPos();
          }
        },
      ),
      (
        'Kulakan',
        Icons.local_shipping_outlined,
        const Color(0xFF7C3AED),
        () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PembelianScreen()),
          );
        },
      ),
      (
        'Laporan',
        Icons.bar_chart_rounded,
        const Color(0xFFF59E0B),
        () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LaporanKoperasiScreen()),
          );
        },
      ),
    ];
  }

  Widget _buildQuickMenuCardGrid(BuildContext context) {
    final items = _quickMenuItems(context);
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: items
            .map(
              (item) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: InkWell(
                    onTap: () {
                      HapticHelper.light();
                      item.$4();
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 4,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: item.$3.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(item.$2, color: item.$3, size: 22),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildQuickMenu(BuildContext context) {
    final items = _quickMenuItems(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Aksi Cepat Kasir',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: items
              .map(
                (item) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      onTap: () {
                        HapticHelper.light();
                        item.$4();
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 6,
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: item.$3.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(item.$2, color: item.$3, size: 22),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.$1,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildStokMenipisSection(
    BuildContext context,
    DashboardProvider dash,
  ) {
    final list = dash.data!.stokMenipis;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Peringatan Stok Menipis',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            TextButton(
              onPressed: () => onOpenInventaris(subTab: 0),
              child: const Text('Kelola'),
            ),
          ],
        ),
        SizedBox(
          height: 108,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, idx) {
              final p = list[idx];
              return SizedBox(
                width: 195,
                child: GlassCard(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        p.namaProduk,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          StatusBadgeChip(
                            label: 'Sisa ${p.stok} ${p.satuan}',
                            tone: p.stok <= 0
                                ? BadgeTone.danger
                                : BadgeTone.warning,
                          ),
                          Text(
                            'Min ${p.stokMinimum}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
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
      ],
    );
  }

  Widget _buildStokMenipisVerticalSection(
    BuildContext context,
    DashboardProvider dash,
  ) {
    final list = dash.data!.stokMenipis;
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Peringatan Stok Menipis',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            TextButton(
              onPressed: () => onOpenInventaris(subTab: 0),
              child: const Text('Kelola'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ...list.map(
          (p) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () => onOpenInventaris(subTab: 0),
              borderRadius: BorderRadius.circular(20),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.namaProduk,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Batas Minimum: ${p.stokMinimum} ${p.satuan}',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusBadgeChip(
                      label: 'Sisa ${p.stok} ${p.satuan}',
                      tone: p.stok <= 0 ? BadgeTone.danger : BadgeTone.warning,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransaksiTerbaruSection(
    BuildContext context,
    DashboardProvider dash,
  ) {
    final list = dash.data?.transaksiTerbaru ?? [];
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Transaksi Terbaru',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        if (list.isEmpty)
          GlassCard(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Text(
                'Belum ada transaksi penjualan hari ini.',
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
            ),
          )
        else
          ...list.map(
            (trx) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailTransaksiScreen(transaksiId: trx.id),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: GlassCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.receipt_rounded,
                          color: cs.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                              '${trx.nomorNota} • ${trx.metodeLabel}',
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
                            CurrencyHelper.formatRupiah(trx.totalAkhir),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          StatusBadgeChip(
                            label: trx.isDibatalkan
                                ? 'Batal'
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
              ),
            ),
          ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MetricTile({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () {
        HapticHelper.light();
        onTap();
      },
      borderRadius: BorderRadius.circular(22),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 17, color: color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
