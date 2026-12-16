import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptic_helper.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<PanitiaImniProvider>();
      provider.fetchNilaiData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<PanitiaImniProvider>();

    return Scaffold(
      appBar: const CustomAppBar(
        titleText: 'Penilaian & Leger IMNI',
        subtitleText: 'Input Nilai Peserta & Leger Ranking IMNI',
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
              if (index == 1) {
                context.read<PanitiaImniProvider>().fetchLegerData();
              }
            },
            items: [
              SegmentedTabItem(
                activeIcon: Icons.edit_note_rounded,
                inactiveIcon: Icons.edit_outlined,
                label: 'Input Nilai Mapel',
                activeColor: isDark
                    ? AppColors.primaryDark
                    : AppColors.primaryLight,
              ),
              SegmentedTabItem(
                activeIcon: Icons.table_chart_rounded,
                inactiveIcon: Icons.table_chart_outlined,
                label: 'Leger & Ranking',
                activeColor: isDark
                    ? AppColors.primaryDark
                    : AppColors.primaryLight,
              ),
            ],
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [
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
              const Icon(
                Icons.error_outline_rounded,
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
                icon: const Icon(Icons.refresh_rounded),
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
                  const Icon(
                    Icons.meeting_room_outlined,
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
                    Icon(
                      Icons.filter_list_rounded,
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
                    prefixIcon: Icon(Icons.meeting_room_rounded, size: 18),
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
                    child: const Icon(
                      Icons.event_busy_rounded,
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
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FormNilaiImniScreen(
                        ruanganId: selectedRuanganId,
                        jadwalUjianId: j.id,
                        mapelName: j.namaMapel,
                        ruanganName: selectedRuanganName,
                        ujianName: ujianName,
                      ),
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
                      child: Icon(
                        Icons.menu_book_rounded,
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
                              Icon(
                                Icons.access_time_rounded,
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
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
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
}
