import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../data/models/pelanggaran_model.dart';
import '../../../providers/pelanggaran_provider.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/segmented_tab_bar.dart';
import '../../widgets/shimmer_loading.dart';

class PelanggaranRuanganScreen extends StatefulWidget {
  const PelanggaranRuanganScreen({super.key});

  @override
  State<PelanggaranRuanganScreen> createState() =>
      _PelanggaranRuanganScreenState();
}

class _PelanggaranRuanganScreenState extends State<PelanggaranRuanganScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PelanggaranProvider>().fetchLaporan(force: true);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Color _kategoriColor(String kategori) {
    switch (kategori.toLowerCase()) {
      case 'berat':
        return AppColors.roseDanger;
      case 'sedang':
        return const Color(0xFFEA580C);
      default:
        return const Color(0xFFD97706);
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'kritis':
        return AppColors.roseDanger;
      case 'peringatan':
        return const Color(0xFFEA580C);
      case 'perhatian':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFF16A34A);
    }
  }

  void _showMuridPelanggaranSheet(
    BuildContext context,
    RekapPoinMuridItem murid,
    List<RiwayatPelanggaranItem> allLogs,
    bool isDark,
  ) {
    HapticHelper.light();
    final logsMurid = allLogs
        .where((item) => item.muridId == murid.muridId)
        .toList();
    final statusClr = _statusColor(murid.statusKedisiplinan);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final colorScheme = Theme.of(ctx).colorScheme;
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.82,
          ),
          decoration: BoxDecoration(
            color: isDark ? colorScheme.surfaceContainer : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.black12,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  AppAvatar(
                    imageUrl: murid.foto,
                    name: murid.nama,
                    radius: 24,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          murid.nama,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'NISM: ${murid.nism} • ${murid.totalKasus} Kasus',
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusClr.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${murid.formattedPoin} Poin',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: statusClr,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(
                height: 1,
                color: colorScheme.outlineVariant.withValues(alpha: 0.4),
              ),
              const SizedBox(height: 12),
              Text(
                'Rincian Pelanggaran (${logsMurid.length})',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              if (logsMurid.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.verified_user_rounded,
                          size: 38,
                          color: Color(0xFF16A34A),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tidak ada catatan pelanggaran pada filter ini.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemCount: logsMurid.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final item = logsMurid[idx];
                      final katColor = _kategoriColor(item.kategori);
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? colorScheme.surfaceContainerHigh
                              : colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: colorScheme.outlineVariant.withValues(
                              alpha: 0.35,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.namaPelanggaran,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: katColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${item.kategori} • +${item.formattedPoin}',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: katColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_rounded,
                                  size: 12,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    item.hariTanggal ?? item.tanggal,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.person_outline_rounded,
                                  size: 13,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'Diinput oleh: ${item.pencatat}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (item.keterangan.isNotEmpty &&
                                item.keterangan != '-') ...[
                              const SizedBox(height: 5),
                              Text(
                                'Catatan: ${item.keterangan}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontStyle: FontStyle.italic,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final provider = context.watch<PelanggaranProvider>();
    final laporan = provider.laporan;

    return Scaffold(
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      appBar: CustomAppBar(
        titleText: 'Pelanggaran & Poin',
        subtitleText: laporan != null
            ? '${laporan.namaRuangan} • ${laporan.tahunPelajaran}'
            : 'Laporan Kedisiplinan Ruangan',
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // Segmented Tab: Perolehan Poin vs Riwayat Pelanggaran
            AnimatedBuilder(
              animation: _tabController,
              builder: (context, _) {
                return SegmentedTabBar(
                  selectedIndex: _tabController.index,
                  onTabChanged: (index) => _tabController.animateTo(index),
                  items: const [
                    SegmentedTabItem(
                      label: 'Perolehan Poin',
                      activeIcon: Icons.leaderboard_rounded,
                      inactiveIcon: Icons.leaderboard_outlined,
                    ),
                    SegmentedTabItem(
                      label: 'Riwayat Pelanggaran',
                      activeIcon: Icons.gavel_rounded,
                      inactiveIcon: Icons.gavel_outlined,
                    ),
                  ],
                );
              },
            ),

            // Filter Bar (Bulan Hijriyah + Kategori + Pencarian)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (val) =>
                              setState(() => _searchQuery = val.trim()),
                          decoration: InputDecoration(
                            hintText: 'Cari murid, NISM, atau pelanggaran...',
                            hintStyle: const TextStyle(fontSize: 12.5),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              size: 20,
                            ),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  )
                                : null,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            filled: true,
                            fillColor: isDark
                                ? colorScheme.surfaceContainerHigh
                                : colorScheme.surfaceContainerLow,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      if (laporan != null &&
                          laporan.bulanHijriyahList.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: isDark
                                ? colorScheme.surfaceContainerHigh
                                : colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int?>(
                              value: provider.selectedBulanHijriyahId,
                              isDense: true,
                              hint: const Text(
                                'Semua Bulan',
                                style: TextStyle(fontSize: 11.5),
                              ),
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                              ),
                              items: [
                                const DropdownMenuItem<int?>(
                                  value: null,
                                  child: Text('Semua Bulan'),
                                ),
                                ...laporan.bulanHijriyahList.map(
                                  (b) => DropdownMenuItem<int?>(
                                    value: b.id,
                                    child: Text(b.namaBulan),
                                  ),
                                ),
                              ],
                              onChanged: (val) {
                                HapticHelper.light();
                                provider.setBulanHijriyah(val);
                              },
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Filter Chips Kategori
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: ['Semua', 'Ringan', 'Sedang', 'Berat'].map((
                        kat,
                      ) {
                        final isSelected = provider.selectedKategori == kat;
                        final chipColor = kat == 'Semua'
                            ? primaryColor
                            : _kategoriColor(kat);
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(
                              kat,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ),
                            selected: isSelected,
                            onSelected: (_) {
                              HapticHelper.light();
                              provider.setKategori(kat);
                            },
                            selectedColor: chipColor,
                            backgroundColor: isDark
                                ? colorScheme.surfaceContainerHigh
                                : colorScheme.surfaceContainerLow,
                            checkmarkColor: Colors.white,
                            showCheckmark: false,
                            side: BorderSide(
                              color: isSelected
                                  ? chipColor
                                  : colorScheme.outlineVariant.withValues(
                                      alpha: 0.4,
                                    ),
                            ),
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            // Body Content
            Expanded(
              child: provider.isLoading && laporan == null
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: ShimmerLoadingList(count: 5, height: 84),
                    )
                  : provider.errorMessage != null && laporan == null
                  ? EmptyStateView(
                      icon: Icons.error_outline_rounded,
                      title: 'Gagal Memuat Data',
                      description: provider.errorMessage!,
                      actionLabel: 'Coba Lagi',
                      onActionTap: () => provider.fetchLaporan(force: true),
                    )
                  : laporan == null
                  ? const EmptyStateView(
                      icon: Icons.gavel_rounded,
                      title: 'Belum Ada Data',
                      description:
                          'Laporan pelanggaran ruangan belum tersedia.',
                    )
                  : RefreshIndicator(
                      onRefresh: () async {
                        HapticHelper.light();
                        await provider.fetchLaporan(force: true);
                      },
                      color: primaryColor,
                      child: TabBarView(
                        controller: _tabController,
                        physics: const BouncingScrollPhysics(),
                        children: [
                          _buildPerolehanPoinTab(
                            laporan,
                            provider,
                            isDark,
                            colorScheme,
                            primaryColor,
                          ),
                          _buildRiwayatTab(
                            laporan,
                            provider,
                            isDark,
                            colorScheme,
                            primaryColor,
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    LaporanPelanggaranModel laporan,
    bool isDark,
    ColorScheme colorScheme,
    Color primaryColor,
  ) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.roseDanger.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.gavel_rounded,
                  color: AppColors.roseDanger,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ruangan ${laporan.namaRuangan} (${laporan.levelNama})',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Rekap pelanggaran yang diinput Ustadz (Read-Only)',
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: colorScheme.outlineVariant.withValues(alpha: 0.35),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatBox(
                  label: 'Total Kasus',
                  value: '${laporan.totalKasus}',
                  color: AppColors.roseDanger,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatBox(
                  label: 'Total Poin',
                  value: laporan.formattedTotalPoin,
                  color: const Color(0xFFD97706),
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatBox(
                  label: 'Murid Tercatat',
                  value:
                      '${laporan.jumlahMuridTercatat}/${laporan.totalMurid}',
                  color: primaryColor,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildKategoriBadge(
                'Ringan',
                laporan.kasusRingan,
                const Color(0xFFD97706),
              ),
              const SizedBox(width: 6),
              _buildKategoriBadge(
                'Sedang',
                laporan.kasusSedang,
                const Color(0xFFEA580C),
              ),
              const SizedBox(width: 6),
              _buildKategoriBadge(
                'Berat',
                laporan.kasusBerat,
                AppColors.roseDanger,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox({
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white60 : Colors.black54,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKategoriBadge(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$label: ',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // TAB 1: LAPORAN PEROLEHAN POIN PER MURID
  // =========================================================================
  Widget _buildPerolehanPoinTab(
    LaporanPelanggaranModel laporan,
    PelanggaranProvider provider,
    bool isDark,
    ColorScheme colorScheme,
    Color primaryColor,
  ) {
    final q = _searchQuery.toLowerCase();
    final filtered = laporan.rekapMurid.where((m) {
      if (q.isEmpty) return true;
      return m.nama.toLowerCase().contains(q) ||
          m.nism.toLowerCase().contains(q) ||
          m.statusKedisiplinan.toLowerCase().contains(q);
    }).toList();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        _buildSummaryCard(laporan, isDark, colorScheme, primaryColor),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'PEROLEHAN POIN MURID (${filtered.length})',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.7,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              'Ketuk murid untuk detail',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: primaryColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: EmptyStateView(
              icon: Icons.person_search_rounded,
              title: 'Murid Tidak Ditemukan',
              description: 'Tidak ada murid yang cocok dengan pencarian Anda.',
            ),
          )
        else
          ...filtered.asMap().entries.map((entry) {
            final rank = entry.key + 1;
            final murid = entry.value;
            final statusClr = _statusColor(murid.statusKedisiplinan);

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                borderRadius: 18,
                onTap: () => _showMuridPelanggaranSheet(
                  context,
                  murid,
                  laporan.riwayatLog,
                  isDark,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 26,
                      child: Text(
                        '#$rank',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: murid.totalPoin > 0
                              ? statusClr
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    AppAvatar(
                      imageUrl: murid.foto,
                      name: murid.nama,
                      radius: 20,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            murid.nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'NISM: ${murid.nism} • ${murid.totalKasus} kasus',
                            style: TextStyle(
                              fontSize: 11,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusClr.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${murid.formattedPoin} Poin',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                              color: statusClr,
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          murid.statusKedisiplinan,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: statusClr,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  // =========================================================================
  // TAB 2: DAFTAR PELANGGARAN YANG DIINPUT USTADZ
  // =========================================================================
  Widget _buildRiwayatTab(
    LaporanPelanggaranModel laporan,
    PelanggaranProvider provider,
    bool isDark,
    ColorScheme colorScheme,
    Color primaryColor,
  ) {
    final q = _searchQuery.toLowerCase();
    final filtered = laporan.riwayatLog.where((item) {
      if (q.isEmpty) return true;
      return item.namaMurid.toLowerCase().contains(q) ||
          item.nism.toLowerCase().contains(q) ||
          item.namaPelanggaran.toLowerCase().contains(q) ||
          item.pencatat.toLowerCase().contains(q) ||
          item.keterangan.toLowerCase().contains(q);
    }).toList();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        _buildSummaryCard(laporan, isDark, colorScheme, primaryColor),
        const SizedBox(height: 14),
        Text(
          'CATATAN PELANGGARAN OLEH USTADZ (${filtered.length})',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.7,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: EmptyStateView(
              icon: Icons.verified_user_rounded,
              title: 'Tidak Ada Pelanggaran',
              description:
                  'Belum ada catatan pelanggaran murid pada periode dan filter ini.',
            ),
          )
        else
          ...filtered.map((item) {
            final katColor = _kategoriColor(item.kategori);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                padding: const EdgeInsets.all(15),
                borderRadius: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: katColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              '+${item.formattedPoin}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: katColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.namaMurid,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'NISM: ${item.nism} • ${item.hariTanggal ?? item.tanggal}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: katColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            item.kategori,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: katColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.04)
                            : Colors.black.withValues(alpha: 0.03),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.namaPelanggaran,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (item.keterangan.isNotEmpty &&
                              item.keterangan != '-') ...[
                            const SizedBox(height: 3),
                            Text(
                              item.keterangan,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontStyle: FontStyle.italic,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.person_rounded,
                          size: 14,
                          color: primaryColor,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Diinput oleh: ${item.pencatat}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
