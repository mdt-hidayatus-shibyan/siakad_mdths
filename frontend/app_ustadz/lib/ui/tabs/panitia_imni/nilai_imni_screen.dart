import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:mdt_hidayatus_shibyan_mobile/ui/widgets/app_icon.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/panitia_imni_model.dart';
import '../../../providers/panitia_imni_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/segmented_tab_bar.dart';
import '../../widgets/shimmer_loading.dart';
import 'form_nilai_imni_screen.dart';

class NilaiImniScreen extends StatefulWidget {
  const NilaiImniScreen({super.key});

  @override
  State<NilaiImniScreen> createState() => _NilaiImniScreenState();
}

class _NilaiImniScreenState extends State<NilaiImniScreen> {
  int _selectedIndex = 0;
  String _progresStatusFilter = 'Semua';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<PanitiaImniProvider>();
      provider.fetchProgresData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themePrimary = Theme.of(context).colorScheme.primary;
    final provider = context.watch<PanitiaImniProvider>();

    return Scaffold(
      appBar: const CustomAppBar(
        titleText: 'Penilaian & Leger IMNI',
        subtitleText: 'Progres, Input Nilai & Leger Ranking IMNI',
      ),
      body: Column(
        children: [
          SegmentedTabBar(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            selectedIndex: _selectedIndex,
            onTabChanged: (index) {
              setState(() {
                _selectedIndex = index;
              });
              final prov = context.read<PanitiaImniProvider>();
              if (index == 0) {
                prov.fetchProgresData();
              } else if (index == 1) {
                prov.fetchNilaiData();
              } else if (index == 2) {
                prov.fetchLegerData();
              }
            },
            items: [
              SegmentedTabItem(
                activeIcon: HugeIcons.strokeRoundedPieChart02,
                inactiveIcon: HugeIcons.strokeRoundedPieChart02,
                label: 'Progres',
                activeColor: themePrimary,
              ),
              SegmentedTabItem(
                activeIcon: HugeIcons.strokeRoundedNoteEdit,
                inactiveIcon: HugeIcons.strokeRoundedPencilEdit01,
                label: 'Input Nilai',
                activeColor: themePrimary,
              ),
              SegmentedTabItem(
                activeIcon: HugeIcons.strokeRoundedTable,
                inactiveIcon: HugeIcons.strokeRoundedTable,
                label: 'Leger',
                activeColor: themePrimary,
              ),
            ],
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                _buildProgresTab(context, provider, isDark),
                _buildInputNilaiTab(context, provider, isDark),
                _buildLegerTab(context, provider, isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB 1: PILIH RUANGAN & KARTU MAPEL UJIAN IMNI (SEPERTI INPUT NILAI UJIAN)
  // =========================================================================
  Widget _buildInputNilaiTab(
    BuildContext context,
    PanitiaImniProvider provider,
    bool isDark,
  ) {
    if (provider.isLoadingNilai && provider.nilaiData == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: ShimmerLoadingList(count: 5, height: 80),
      );
    }

    if (provider.errorMessage != null && provider.nilaiData == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppIcon(
                icon: HugeIcons.strokeRoundedAlertCircle,
                size: 48,
                color: AppColors.roseDanger,
              ),
              const SizedBox(height: 12),
              Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => provider.fetchNilaiData(),
                icon: const AppIcon(icon: HugeIcons.strokeRoundedRefresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.nilaiDaftarRuangan.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => provider.fetchNilaiData(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          children: [
            GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const AppIcon(
                    icon: HugeIcons.strokeRoundedDoor01,
                    size: 48,
                    color: AppColors.amberAccent,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Belum Ada Ruangan Peserta IMNI',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pastikan daftar peserta ujian IMNI dan pembagian ruangannya sudah diatur pada tahun pelajaran aktif.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? const Color(0xFF8D9387)
                          : const Color(0xFF73796E),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final jadwals = provider.nilaiJadwalList;
    final selectedRuangan = provider.nilaiDaftarRuangan.firstWhere(
      (r) => r.id == provider.nilaiRuanganId,
      orElse: () => provider.nilaiDaftarRuangan.first,
    );
    final selectedRuanganId = provider.nilaiRuanganId ?? selectedRuangan.id;
    final selectedRuanganName = provider.nilaiSelectedRuanganNama.isNotEmpty
        ? provider.nilaiSelectedRuanganNama
        : selectedRuangan.namaRuangan;
    final ujianName =
        (provider.nilaiData?.ujian is Map &&
            provider.nilaiData!.ujian['nama_ujian'] != null)
        ? provider.nilaiData!.ujian['nama_ujian'].toString()
        : 'Ujian IMNI';

    return RefreshIndicator(
      onRefresh: () => provider.fetchNilaiData(ruanganId: selectedRuanganId),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          MediaQuery.of(context).padding.bottom + 16,
        ),
        children: [
          // 1. Filter Ruangan Peserta IMNI
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppIcon(
                      icon: HugeIcons.strokeRoundedFilterHorizontal,
                      size: 18,
                      color: isDark
                          ? AppColors.primaryDark
                          : AppColors.primaryLight,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Pilih Ruangan & Mata Pelajaran IMNI',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<int>(
                  key: ValueKey('ruangan_${provider.nilaiRuanganId}'),
                  initialValue:
                      provider.nilaiDaftarRuangan.any(
                        (r) => r.id == provider.nilaiRuanganId,
                      )
                      ? provider.nilaiRuanganId
                      : (provider.nilaiDaftarRuangan.isNotEmpty
                            ? provider.nilaiDaftarRuangan.first.id
                            : null),
                  decoration: const InputDecoration(
                    labelText: 'Ruangan Peserta IMNI',
                    prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedDoor01, size: 18),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  items: provider.nilaiDaftarRuangan.map((r) {
                    return DropdownMenuItem<int>(
                      value: r.id,
                      child: Text(
                        '${r.namaRuangan} (${r.namaLevel} - ${r.kodeTingkat})',
                        style: const TextStyle(fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      HapticHelper.light();
                      provider.selectNilaiRuangan(val);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. Daftar Mapel Ujian IMNI (Tap Card -> FormNilaiImniScreen)
          if (provider.isLoadingNilai && jadwals.isEmpty)
            const ShimmerLoadingList(count: 4, height: 82)
          else if (jadwals.isEmpty)
            GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.amberAccent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const AppIcon(
                      icon: HugeIcons.strokeRoundedCalendarRemove01,
                      size: 42,
                      color: AppColors.amberAccent,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Jadwal IMNI Belum Dibuat',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Mata pelajaran ujian IMNI akan tampil setelah jadwal ujian untuk level ruangan ini ditambahkan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? const Color(0xFF8D9387)
                          : const Color(0xFF73796E),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Mata Pelajaran Ujian IMNI',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${jadwals.length} Mapel Terjadwal',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? const Color(0xFF8D9387)
                        : const Color(0xFF73796E),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            ...jadwals.map((j) {
              Color statusColor = Colors.grey;
              if (j.statusInput == 'Selesai') {
                statusColor = isDark
                    ? AppColors.primaryDark
                    : AppColors.primaryLight;
              } else if (j.statusInput.contains('Draf')) {
                statusColor = AppColors.amberAccent;
              }

              final dateStr = j.hariTanggalSingkat ?? j.hariTanggal ?? '-';
              final timeStr = (j.waktuMulai != null && j.waktuSelesai != null)
                  ? '${j.waktuMulai} - ${j.waktuSelesai}'
                  : '';
              final jadwalInfo = timeStr.isNotEmpty
                  ? '$dateStr • $timeStr'
                  : dateStr;
              final dinilai = j.jumlahDinilai ?? 0;

              return GlassCard(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                onTap: () {
                  HapticHelper.light();
                  ResponsiveLayout.openFormScreen(
                    context,
                    maxWidth: 620,
                    builder: (_) => FormNilaiImniScreen(
                      ruanganId: selectedRuanganId,
                      jadwalUjianId: j.id,
                      mapelName: j.namaMapel,
                      ruanganName: selectedRuanganName,
                      ujianName: ujianName,
                    ),
                  ).then((_) {
                    provider.fetchNilaiData(ruanganId: provider.nilaiRuanganId);
                  });
                },
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color:
                            (isDark
                                    ? AppColors.primaryDark
                                    : AppColors.primaryLight)
                                .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: AppIcon(
                        icon: HugeIcons.strokeRoundedBook02,
                        size: 20,
                        color: isDark
                            ? AppColors.primaryDark
                            : AppColors.primaryLight,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            j.namaMapel,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              AppIcon(
                                icon: HugeIcons.strokeRoundedClock01,
                                size: 12,
                                color: isDark
                                    ? const Color(0xFF8D9387)
                                    : const Color(0xFF73796E),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  jadwalInfo,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark
                                        ? const Color(0xFF8D9387)
                                        : const Color(0xFF73796E),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Progress Status Badge & Chevron (identik dengan InputNilaiTabView)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: statusColor.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            j.totalMurid > 0
                                ? '${j.statusInput} ($dinilai/${j.totalMurid})'
                                : j.statusInput,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const AppIcon(
                          icon: HugeIcons.strokeRoundedArrowRight01,
                          size: 14,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  // =========================================================================
  // TAB 2: LEGER NILAI & RANKING IMNI
  // =========================================================================
  Widget _buildLegerTab(
    BuildContext context,
    PanitiaImniProvider provider,
    bool isDark,
  ) {
    final legerData = provider.legerData;
    final stat = legerData?.statistik;
    final legerRows = legerData?.leger ?? [];

    return RefreshIndicator(
      onRefresh: () async {
        await provider.fetchLegerData();
      },
      child: CustomScrollView(
        slivers: [
          // Filter Ruangan
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF161F16) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? Colors.white12 : Colors.black12,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    value:
                        provider.legerDaftarRuangan.any(
                          (r) => r.id == provider.legerRuanganId,
                        )
                        ? provider.legerRuanganId
                        : (provider.legerDaftarRuangan.isNotEmpty
                              ? provider.legerDaftarRuangan.first.id
                              : null),
                    hint: const Text('Pilih Ruangan IMNI'),
                    items: provider.legerDaftarRuangan.map((r) {
                      return DropdownMenuItem<int>(
                        value: r.id,
                        child: Text(
                          '${r.namaRuangan} (${r.namaLevel} - ${r.kodeTingkat})',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        provider.selectLegerRuangan(val);
                      }
                    },
                  ),
                ),
              ),
            ),
          ),

          // Statistik Cards
          if (stat != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: GlassCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildLegerMiniStat(
                        'Peserta',
                        '${stat.totalMurid}',
                        AppColors.skyBlueAccent,
                        isDark,
                      ),
                      _buildLegerMiniStat(
                        'Rata-rata',
                        '${stat.rataRataKelas}',
                        isDark ? AppColors.primaryDark : AppColors.primaryLight,
                        isDark,
                      ),
                      _buildLegerMiniStat(
                        'Tertinggi',
                        '${stat.nilaiTertinggi}',
                        AppColors.amberAccent,
                        isDark,
                      ),
                      _buildLegerMiniStat(
                        'Terendah',
                        '${stat.nilaiTerendah}',
                        AppColors.roseDanger,
                        isDark,
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Leger List Cards
          if (provider.isLoadingLeger)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: ShimmerLoadingList(count: 6, height: 80),
              ),
            )
          else if (legerRows.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    'Belum ada data nilai leger IMNI.',
                    style: TextStyle(
                      color: isDark ? Colors.white38 : Colors.black38,
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final row = legerRows[index];
                  return _buildLegerCard(context, row, isDark);
                }, childCount: legerRows.length),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLegerMiniStat(
    String label,
    String value,
    Color color,
    bool isDark,
  ) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isDark ? const Color(0xFF8D9387) : const Color(0xFF73796E),
          ),
        ),
      ],
    );
  }

  Widget _buildLegerCard(
    BuildContext context,
    LegerImniRowItem row,
    bool isDark,
  ) {
    Color rankColor;
    if (row.ranking == 1) {
      rankColor = const Color(0xFFFFD700); // Gold
    } else if (row.ranking == 2) {
      rankColor = const Color(0xFFC0C0C0); // Silver
    } else if (row.ranking == 3) {
      rankColor = const Color(0xFFCD7F32); // Bronze
    } else {
      rankColor = Colors.grey;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161F16) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: row.ranking <= 3
              ? rankColor.withValues(alpha: 0.5)
              : (isDark
                    ? Colors.white10
                    : Colors.black.withValues(alpha: 0.06)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: rankColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: rankColor, width: 1.5),
                ),
                child: Center(
                  child: Text(
                    '#${row.ranking}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: rankColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.nama,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'No. ${row.nomorPeserta} • ${row.nism}',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? const Color(0xFF8D9387)
                            : const Color(0xFF73796E),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Rata: ${row.rataRata}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isDark
                          ? AppColors.primaryDark
                          : AppColors.primaryLight,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.skyBlueAccent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Predikat: ${row.predikat}',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: AppColors.skyBlueAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 8),

          // Scores breakdown horizontal chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: row.nilaiMapel.entries.map((entry) {
                return Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1E261E)
                        : const Color(0xFFF3F7F2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '${entry.key}: ',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        entry.value != null
                            ? (entry.value! % 1 == 0
                                  ? entry.value!.toInt().toString()
                                  : entry.value!.toString())
                            : '-',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB 3: PROGRES INPUT NILAI IMNI PER RUANGAN & MATA PELAJARAN
  // =========================================================================
  bool _matchesProgresFilter(ProgresMapelImniItem item) {
    switch (_progresStatusFilter) {
      case 'Selesai':
        return item.statusInput == 'Selesai';
      case 'Draf':
        return item.statusInput.contains('Draf');
      case 'Belum Diisi':
        return item.statusInput == 'Belum Diisi';
      default:
        return true;
    }
  }

  String _formatPercent(double value) {
    return value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(1);
  }

  Widget _buildProgresTab(
    BuildContext context,
    PanitiaImniProvider provider,
    bool isDark,
  ) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final mutedTextColor = isDark
        ? const Color(0xFF8D9387)
        : const Color(0xFF73796E);

    if (provider.isLoadingProgres && provider.progresData == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: ShimmerLoadingList(count: 5, height: 96),
      );
    }

    if (provider.errorMessage != null && provider.progresData == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppIcon(
                icon: HugeIcons.strokeRoundedAlertCircle,
                size: 48,
                color: AppColors.roseDanger,
              ),
              const SizedBox(height: 12),
              Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => provider.fetchProgresData(),
                icon: const AppIcon(icon: HugeIcons.strokeRoundedRefresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final progresData = provider.progresData;
    if (progresData == null ||
        (progresData.ruangans.isEmpty && progresData.daftarRuangan.isEmpty)) {
      return RefreshIndicator(
        onRefresh: () => provider.fetchProgresData(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          children: [
            GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const AppIcon(
                    icon: HugeIcons.strokeRoundedPieChart02,
                    size: 48,
                    color: AppColors.amberAccent,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Belum Ada Data Progres IMNI',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Progres input nilai akan tampil setelah ruangan peserta dan jadwal ujian IMNI tersedia pada tahun pelajaran aktif.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: mutedTextColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final summary = progresData.summary;
    final filteredRuangans = progresData.ruangans
        .map((r) {
          final filteredMapels = r.mapels
              .where(_matchesProgresFilter)
              .toList();
          return (ruangan: r, mapels: filteredMapels);
        })
        .where(
          (entry) =>
              _progresStatusFilter == 'Semua' || entry.mapels.isNotEmpty,
        )
        .toList();

    final statusFilters = [
      (label: 'Semua', count: summary.totalMapelSlot),
      (label: 'Belum Diisi', count: summary.totalBelum),
      (label: 'Draf', count: summary.totalDraf),
      (label: 'Selesai', count: summary.totalSelesai),
    ];

    return RefreshIndicator(
      onRefresh: () => provider.fetchProgresData(),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          MediaQuery.of(context).padding.bottom + 24,
        ),
        children: [
          // 1. Ringkasan Progres Keseluruhan
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppIcon(
                      icon: HugeIcons.strokeRoundedAnalytics01,
                      size: 18,
                      color: primaryColor,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Progres Input Nilai IMNI',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${summary.totalRuangan} Ruangan • ${summary.totalMapelSlot} Mapel',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${_formatPercent(summary.persentaseSelesai)}%',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          'Mapel selesai / publish',
                          style: TextStyle(fontSize: 12, color: mutedTextColor),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        'Terisi ${_formatPercent(summary.persentaseNilai)}%',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (summary.persentaseSelesai / 100).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: primaryColor.withValues(
                      alpha: isDark ? 0.18 : 0.14,
                    ),
                    valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _buildProgresSummaryTile(
                        label: 'Selesai',
                        value: '${summary.totalSelesai}',
                        color: primaryColor,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildProgresSummaryTile(
                        label: 'Draf',
                        value: '${summary.totalDraf}',
                        color: AppColors.amberAccent,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildProgresSummaryTile(
                        label: 'Belum Diisi',
                        value: '${summary.totalBelum}',
                        color: AppColors.roseDanger,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 2. Filter Ruangan & Status
          GlassCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<int?>(
                  key: ValueKey('progres_ruangan_${provider.progresRuanganId}'),
                  initialValue:
                      provider.progresDaftarRuangan.any(
                        (r) => r.id == provider.progresRuanganId,
                      )
                      ? provider.progresRuanganId
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Filter Ruangan IMNI',
                    prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedDoor01, size: 18),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text(
                        'Semua Ruangan IMNI',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    ...provider.progresDaftarRuangan.map((r) {
                      return DropdownMenuItem<int?>(
                        value: r.id,
                        child: Text(
                          '${r.namaRuangan} (${r.namaLevel} - ${r.kodeTingkat})',
                          style: const TextStyle(fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }),
                  ],
                  onChanged: (val) {
                    HapticHelper.light();
                    provider.selectProgresRuangan(val);
                  },
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: statusFilters.map((f) {
                      final isSelected = _progresStatusFilter == f.label;
                      Color chipColor = primaryColor;
                      if (f.label == 'Draf') {
                        chipColor = AppColors.amberAccent;
                      } else if (f.label == 'Belum Diisi') {
                        chipColor = AppColors.roseDanger;
                      }
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            '${f.label} (${f.count})',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isSelected
                                  ? chipColor
                                  : (isDark ? Colors.white70 : Colors.black87),
                            ),
                          ),
                          selected: isSelected,
                          showCheckmark: false,
                          selectedColor: chipColor.withValues(alpha: 0.16),
                          backgroundColor: isDark
                              ? const Color(0xFF1E261E)
                              : const Color(0xFFF3F7F2),
                          side: BorderSide(
                            color: isSelected
                                ? chipColor.withValues(alpha: 0.5)
                                : Colors.transparent,
                          ),
                          onSelected: (_) {
                            HapticHelper.light();
                            setState(() {
                              _progresStatusFilter = f.label;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (provider.isLoadingProgres)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LinearProgressIndicator(
                minHeight: 2,
                color: primaryColor,
                backgroundColor: primaryColor.withValues(alpha: 0.15),
              ),
            ),

          // 3. Daftar Progres per Ruangan
          if (filteredRuangans.isEmpty)
            GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  AppIcon(
                    icon: HugeIcons.strokeRoundedFilterRemove,
                    size: 40,
                    color: mutedTextColor,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Tidak ada mapel dengan status "$_progresStatusFilter"',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Ubah filter status atau ruangan untuk melihat progres lainnya.',
                    style: TextStyle(fontSize: 12, color: mutedTextColor),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...filteredRuangans.map(
              (entry) => _buildProgresRuanganCard(
                context,
                provider,
                entry.ruangan,
                entry.mapels,
                isDark,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProgresSummaryTile({
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFFBCC4B6) : const Color(0xFF555B50),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _openFormNilaiFromProgres(
    BuildContext context,
    PanitiaImniProvider provider,
    ProgresRuanganImniItem ruangan,
    ProgresMapelImniItem mapel,
  ) {
    HapticHelper.light();
    ResponsiveLayout.openFormScreen(
      context,
      maxWidth: 620,
      builder: (_) => FormNilaiImniScreen(
        ruanganId: ruangan.ruanganId,
        jadwalUjianId: mapel.jadwalUjianId,
        mapelName: mapel.namaMapel,
        ruanganName: ruangan.namaRuangan,
        ujianName: mapel.namaUjian,
      ),
    ).then((_) {
      provider.fetchProgresData();
      if (provider.nilaiData != null) {
        provider.fetchNilaiData(ruanganId: provider.nilaiRuanganId);
      }
    });
  }

  Widget _buildProgresRuanganCard(
    BuildContext context,
    PanitiaImniProvider provider,
    ProgresRuanganImniItem ruangan,
    List<ProgresMapelImniItem> filteredMapels,
    bool isDark,
  ) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final mutedTextColor = isDark
        ? const Color(0xFF8D9387)
        : const Color(0xFF73796E);
    final isComplete =
        ruangan.totalMapel > 0 && ruangan.mapelSelesai == ruangan.totalMapel;

    final belumMapels = ruangan.mapels
        .where((m) => m.statusInput == 'Belum Diisi')
        .toList();
    final drafMapels = ruangan.mapels
        .where((m) => m.statusInput.contains('Draf'))
        .toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161F16) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isComplete
              ? primaryColor.withValues(alpha: 0.45)
              : (isDark
                    ? Colors.white10
                    : Colors.black.withValues(alpha: 0.06)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            HapticHelper.light();
            _showDetailProgresRuanganSheet(context, provider, ruangan, isDark);
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Ruangan
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: AppIcon(
                        icon: isComplete
                            ? HugeIcons.strokeRoundedCheckmarkBadge01
                            : HugeIcons.strokeRoundedDoor01,
                        size: 20,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ruangan.namaRuangan,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${ruangan.namaLevel} (${ruangan.kodeTingkat}) • ${ruangan.totalMurid} Peserta',
                            style: TextStyle(
                              fontSize: 11,
                              color: mutedTextColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${_formatPercent(ruangan.persentaseSelesai)}%',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                        Text(
                          '${ruangan.mapelSelesai}/${ruangan.totalMapel} Fan',
                          style: TextStyle(fontSize: 10, color: mutedTextColor),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Progress Bar Ruangan
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: (ruangan.persentaseSelesai / 100).clamp(0.0, 1.0),
                    minHeight: 7,
                    backgroundColor: primaryColor.withValues(
                      alpha: isDark ? 0.18 : 0.14,
                    ),
                    valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                  ),
                ),
                const SizedBox(height: 8),

                // Ringkasan angka + tombol Detail
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        children: [
                          _buildMiniDotLabel(
                            'Selesai: ${ruangan.mapelSelesai}',
                            primaryColor,
                          ),
                          _buildMiniDotLabel(
                            'Draf: ${ruangan.mapelDraf}',
                            AppColors.amberAccent,
                          ),
                          _buildMiniDotLabel(
                            'Belum: ${ruangan.mapelBelum}',
                            AppColors.roseDanger,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Detail',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: mutedTextColor,
                      ),
                    ),
                    AppIcon(
                      icon: HugeIcons.strokeRoundedArrowRight01,
                      size: 16,
                      color: mutedTextColor,
                    ),
                  ],
                ),

                // Badge Fan di bawah Progress Bar
                const SizedBox(height: 10),
                if (ruangan.mapels.isEmpty)
                  Text(
                    'Belum ada jadwal fan ujian IMNI untuk ruangan ini.',
                    style: TextStyle(fontSize: 11, color: mutedTextColor),
                  )
                else if (_progresStatusFilter == 'Selesai')
                  _buildFanBadgeSection(
                    context: context,
                    provider: provider,
                    ruangan: ruangan,
                    title: 'Fan selesai (${filteredMapels.length}):',
                    mapels: filteredMapels,
                    badgeColor: primaryColor,
                    showCountSuffix: false,
                    isDark: isDark,
                  )
                else if (_progresStatusFilter == 'Draf')
                  _buildFanBadgeSection(
                    context: context,
                    provider: provider,
                    ruangan: ruangan,
                    title: 'Fan masih draf (${filteredMapels.length}):',
                    mapels: filteredMapels,
                    badgeColor: AppColors.amberAccent,
                    showCountSuffix: true,
                    isDark: isDark,
                  )
                else if (_progresStatusFilter == 'Belum Diisi')
                  _buildFanBadgeSection(
                    context: context,
                    provider: provider,
                    ruangan: ruangan,
                    title: 'Fan belum terinput (${filteredMapels.length}):',
                    mapels: filteredMapels,
                    badgeColor: AppColors.roseDanger,
                    showCountSuffix: false,
                    isDark: isDark,
                  )
                else if (belumMapels.isEmpty && drafMapels.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: primaryColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppIcon(
                          icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                          size: 14,
                          color: primaryColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Semua fan sudah terinput & selesai',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  if (belumMapels.isNotEmpty)
                    _buildFanBadgeSection(
                      context: context,
                      provider: provider,
                      ruangan: ruangan,
                      title: 'Fan belum terinput (${belumMapels.length}):',
                      mapels: belumMapels,
                      badgeColor: AppColors.roseDanger,
                      showCountSuffix: false,
                      isDark: isDark,
                    ),
                  if (belumMapels.isNotEmpty && drafMapels.isNotEmpty)
                    const SizedBox(height: 8),
                  if (drafMapels.isNotEmpty)
                    _buildFanBadgeSection(
                      context: context,
                      provider: provider,
                      ruangan: ruangan,
                      title: 'Fan masih draf (${drafMapels.length}):',
                      mapels: drafMapels,
                      badgeColor: AppColors.amberAccent,
                      showCountSuffix: true,
                      isDark: isDark,
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFanBadgeSection({
    required BuildContext context,
    required PanitiaImniProvider provider,
    required ProgresRuanganImniItem ruangan,
    required String title,
    required List<ProgresMapelImniItem> mapels,
    required Color badgeColor,
    required bool showCountSuffix,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: badgeColor,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: mapels.map((m) {
            final label = showCountSuffix
                ? '${m.namaMapel} (${m.jumlahDinilai}/${m.totalMurid})'
                : m.namaMapel;
            return InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () =>
                  _openFormNilaiFromProgres(context, provider, ruangan, m),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: isDark ? 0.16 : 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.35)),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: badgeColor,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  void _showDetailProgresRuanganSheet(
    BuildContext context,
    PanitiaImniProvider provider,
    ProgresRuanganImniItem ruangan,
    bool isDark,
  ) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final mutedTextColor = isDark
        ? const Color(0xFF8D9387)
        : const Color(0xFF73796E);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF161F16) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.black12,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ruangan.namaRuangan,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${ruangan.namaLevel} (${ruangan.kodeTingkat}) • ${ruangan.mapelSelesai}/${ruangan.totalMapel} Fan Selesai',
                              style: TextStyle(
                                fontSize: 12,
                                color: mutedTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${_formatPercent(ruangan.persentaseSelesai)}%',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: EdgeInsets.fromLTRB(
                      16,
                      8,
                      16,
                      MediaQuery.of(sheetContext).padding.bottom + 16,
                    ),
                    itemCount: ruangan.mapels.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final m = ruangan.mapels[index];
                      Color statusColor = mutedTextColor;
                      if (m.statusInput == 'Selesai') {
                        statusColor = primaryColor;
                      } else if (m.statusInput.contains('Draf')) {
                        statusColor = AppColors.amberAccent;
                      } else if (m.statusInput == 'Belum Diisi') {
                        statusColor = AppColors.roseDanger;
                      }

                      final timeStr =
                          (m.waktuMulai != null &&
                              m.waktuMulai!.isNotEmpty &&
                              m.waktuSelesai != null &&
                              m.waktuSelesai!.isNotEmpty)
                          ? '${m.waktuMulai} - ${m.waktuSelesai}'
                          : '';
                      final jadwalText = timeStr.isNotEmpty
                          ? '${m.hariTanggalSingkat} • $timeStr'
                          : m.hariTanggalSingkat;

                      return InkWell(
                        onTap: () {
                          Navigator.pop(sheetContext);
                          _openFormNilaiFromProgres(
                            context,
                            provider,
                            ruangan,
                            m,
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      m.namaMapel,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColor.withValues(
                                        alpha: 0.14,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: statusColor.withValues(
                                          alpha: 0.4,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      m.statusInput,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: statusColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      jadwalText,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: mutedTextColor,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    '${m.jumlahDinilai}/${m.totalMurid} murid',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: statusColor,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  AppIcon(
                                    icon: HugeIcons.strokeRoundedArrowRight01,
                                    size: 16,
                                    color: mutedTextColor,
                                  ),
                                ],
                              ),
                              if (m.diinputOleh != null &&
                                  m.diinputOleh!.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Diinput: ${m.diinputOleh}${m.terakhirDiubah != null && m.terakhirDiubah!.isNotEmpty ? ' • ${m.terakhirDiubah}' : ''}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: mutedTextColor,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildMiniDotLabel(String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
