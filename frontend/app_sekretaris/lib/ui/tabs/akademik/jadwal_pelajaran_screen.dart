import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../data/models/akademik_model.dart';
import '../../../providers/akademik_provider.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/segmented_tab_bar.dart';
import '../../widgets/shimmer_loading.dart';

class JadwalPelajaranScreen extends StatefulWidget {
  final bool embedded;

  const JadwalPelajaranScreen({super.key, this.embedded = false});

  @override
  State<JadwalPelajaranScreen> createState() => _JadwalPelajaranScreenState();
}

class _JadwalPelajaranScreenState extends State<JadwalPelajaranScreen> {
  final List<String> _daftarHari = [
    'Sabtu',
    'Ahad',
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AkademikProvider>().fetchJadwalPelajaran();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final akademik = context.watch<AkademikProvider>();
    final jadwalData = akademik.jadwalData;
    final hariAktif = akademik.selectedHari;
    final isWaliMode = akademik.isWaliMode;
    final isSemuaRuanganMode = akademik.isSemuaRuanganMode;
    final semuaRuanganList = jadwalData?.daftarSemuaRuangan ?? [];

    final tabItems = <SegmentedTabItem>[
      SegmentedTabItem(
        activeIcon: Icons.meeting_room_rounded,
        inactiveIcon: Icons.meeting_room_outlined,
        label: jadwalData?.ruanganWaliNama ?? 'Ruangan Binaan',
      ),
      const SegmentedTabItem(
        activeIcon: Icons.grid_view_rounded,
        inactiveIcon: Icons.grid_view_outlined,
        label: 'Semua Ruangan',
      ),
    ];
    final safeTabIndex = akademik.jadwalModeIndex.clamp(0, tabItems.length - 1);

    // Ambil list jadwal aktif berdasarkan mode
    final activeList = akademik.activeJadwalPerHari;
    final hariItem = activeList.firstWhere(
      (h) => h.hari == hariAktif,
      orElse: () => HariJadwalItem(hari: hariAktif, totalSesi: 0, sesi: []),
    );

    final listContent = RefreshIndicator(
      onRefresh: () => akademik.fetchJadwalPelajaran(
        semuaRuanganId: akademik.selectedSemuaRuanganId,
      ),
      color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          40 + MediaQuery.of(context).padding.bottom,
        ),
        children: [
          // 1. Tab Switcher (Ruangan Binaan / Semua Ruangan)
          SegmentedTabBar(
            margin: const EdgeInsets.only(bottom: 16),
            selectedIndex: safeTabIndex,
            onTabChanged: (index) {
              akademik.setJadwalModeIndex(index);
            },
            items: tabItems,
          ),

            // 1b. Filter Ruangan Berdasarkan Urutan Level (Khusus Tab Semua Ruangan)
            if (isSemuaRuanganMode) ...[
              GlassCard(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.filter_list_rounded,
                          size: 16,
                          color: isDark
                              ? AppColors.primaryDark
                              : AppColors.primaryLight,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Pilih Ruangan (Urut Level)',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (semuaRuanganList.isNotEmpty)
                          Text(
                            '${semuaRuanganList.length} Ruangan',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<int>(
                      key: ValueKey(
                        'semua_ruangan_${akademik.selectedSemuaRuanganId}',
                      ),
                      initialValue:
                          semuaRuanganList.any(
                            (r) => r.id == akademik.selectedSemuaRuanganId,
                          )
                          ? akademik.selectedSemuaRuanganId
                          : (semuaRuanganList.isNotEmpty
                                ? semuaRuanganList.first.id
                                : null),
                      isExpanded: true,
                      menuMaxHeight: 380,
                      decoration: const InputDecoration(
                        labelText: 'Ruangan Kelas',
                        prefixIcon: Icon(Icons.meeting_room_rounded, size: 18),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      items: semuaRuanganList.map((r) {
                        return DropdownMenuItem<int>(
                          value: r.id,
                          child: Text(
                            '${r.namaRuangan} (${r.namaLevel})',
                            style: const TextStyle(fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          HapticHelper.light();
                          akademik.selectSemuaRuangan(val);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],

            // 2. Ringkasan Beban Mengajar / Jadwal Kelas M3E Hero Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.surfaceContainerHighDark
                    : AppColors.surfaceContainerHighLight,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.primaryContainerDark
                          : AppColors.primaryContainerLight,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      (isWaliMode || isSemuaRuanganMode)
                          ? Icons.meeting_room_rounded
                          : Icons.schedule_rounded,
                      color: isDark
                          ? AppColors.primaryDark
                          : AppColors.primaryLight,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                isSemuaRuanganMode
                                    ? 'Ruangan ${jadwalData?.selectedSemuaRuanganNama ?? '-'}'
                                    : (isWaliMode
                                          ? 'Ruangan ${jadwalData?.ruanganWaliNama ?? '-'}'
                                          : (jadwalData?.ustadzNama ??
                                                'Pengajar')),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.primaryDark.withValues(alpha: 0.15)
                                    : AppColors.primaryLight.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isDark
                                      ? AppColors.primaryDark.withValues(alpha: 0.3)
                                      : AppColors.primaryLight.withValues(alpha: 0.25),
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                isSemuaRuanganMode
                                    ? (jadwalData?.selectedSemuaLevelNama ??
                                          '-')
                                    : (isWaliMode
                                          ? (jadwalData?.levelWaliNama ??
                                                'Wali')
                                          : 'Pengampu'),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.primaryDark
                                      : AppColors.primaryLight,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isSemuaRuanganMode
                              ? 'Wali: ${jadwalData?.selectedSemuaWaliNama ?? '-'} • ${jadwalData?.totalJadwalSemuaRuanganMingguan ?? 0} Sesi / Minggu'
                              : (isWaliMode
                                    ? 'Total: ${jadwalData?.totalJadwalRuanganMingguan ?? 0} Sesi Pelajaran / Minggu'
                                    : 'Total: ${jadwalData?.totalJadwalMingguan ?? 0} Sesi Mengajar / Minggu'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. Day Selector M3E Horizontal Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _daftarHari.map((hari) {
                  final isSelected = hari == hariAktif;
                  final totalSesiHari = activeList
                      .firstWhere(
                        (h) => h.hari == hari,
                        orElse: () =>
                            HariJadwalItem(hari: hari, totalSesi: 0, sesi: []),
                      )
                      .totalSesi;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: M3ScaleOnPress(
                      onTap: () {
                        HapticHelper.light();
                        akademik.setSelectedHari(hari);
                      },
                      pressedScale: 0.94,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (isDark
                                    ? AppColors.primaryDark
                                    : AppColors.primaryLight)
                              : (isDark
                                    ? AppColors.surfaceContainerHighDark
                                    : AppColors.surfaceContainerHighLight),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? Colors.transparent
                                : (isDark
                                    ? AppColors.outlineDark
                                    : AppColors.outlineLight),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              hari,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w600,
                                color: isSelected
                                    ? (isDark ? Colors.black : Colors.white)
                                    : (isDark
                                          ? const Color(0xFFCBD5E1)
                                          : const Color(0xFF475569)),
                              ),
                            ),
                            if (totalSesiHari > 0) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? (isDark
                                            ? Colors.black26
                                            : Colors.white24)
                                      : (isDark
                                            ? Colors.white.withValues(alpha: 0.1)
                                            : Colors.black.withValues(alpha: 0.06)),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$totalSesiHari',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? (isDark ? Colors.black : Colors.white)
                                        : (isDark
                                              ? Colors.white70
                                              : Colors.black87),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // 4. Sesi List on Selected Day
            if (akademik.isLoadingJadwal)
              const ShimmerLoadingList(count: 3)
            else if (akademik.jadwalError != null && jadwalData == null)
              SizedBox(
                width: double.infinity,
                child: GlassCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 40,
                        color: AppColors.roseDanger,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        akademik.jadwalError!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: () => akademik.fetchJadwalPelajaran(
                          semuaRuanganId: akademik.selectedSemuaRuanganId,
                        ),
                        icon: const Icon(Icons.refresh_rounded, size: 16),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              )
            else if (hariItem.sesi.isEmpty)
              GlassCard(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(
                      Icons.event_busy_rounded,
                      size: 40,
                      color: isDark
                          ? const Color(0xFF8D9387)
                          : const Color(0xFF73796E),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isSemuaRuanganMode
                          ? 'Tidak ada jadwal Ruangan ${jadwalData?.selectedSemuaRuanganNama ?? ''} pada hari $hariAktif.'
                          : 'Tidak ada jadwal Ruangan ${jadwalData?.ruanganWaliNama ?? ''} pada hari $hariAktif.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              )
            else
              ...hariItem.sesi.map((s) {
                return GlassCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Timing & Info Tag
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.surfaceContainerHighestDark
                                  : AppColors.surfaceContainerHighestLight,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.outlineDark
                                    : AppColors.outlineLight,
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.access_time_rounded,
                                  size: 13,
                                  color: isDark
                                      ? AppColors.primaryDark
                                      : AppColors.primaryLight,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  s.jam,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? const Color(0xFFCBD5E1)
                                        : const Color(0xFF334155),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (s.isTeamTeaching)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.indigo.withValues(alpha: 0.2)
                                        : Colors.indigo.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.indigo.withValues(alpha: 0.4)
                                          : Colors.indigo.shade200,
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.groups_rounded,
                                        size: 13,
                                        color: isDark
                                            ? Colors.indigoAccent.shade100
                                            : Colors.indigo.shade700,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Team (${s.daftarUstadz.length})',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.bold,
                                          color: isDark
                                              ? Colors.indigoAccent.shade100
                                              : Colors.indigo.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.primaryDark.withValues(
                                          alpha: 0.15,
                                        )
                                      : AppColors.primaryContainerLight,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isDark
                                        ? AppColors.primaryDark.withValues(
                                            alpha: 0.25,
                                          )
                                        : AppColors.primaryLight.withValues(
                                            alpha: 0.15,
                                          ),
                                    width: 0.8,
                                  ),
                                ),
                                child: Text(
                                  'Ruangan: ${s.ruangan}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? AppColors.primaryDark
                                        : AppColors.primaryLight,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Nama Pelajaran
                      Text(
                        s.mapel,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),

                      // Gedung & Kamar
                      Row(
                        children: [
                          Icon(
                            Icons.apartment_rounded,
                            size: 14,
                            color: isDark
                                ? const Color(0xFF8D9387)
                                : const Color(0xFF73796E),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'Gedung : ${s.lokasiGedungKamar}',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? const Color(0xFF8D9387)
                                    : const Color(0xFF73796E),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),

                      // Info Ustadz Pengampu (Mode Wali Ruangan, Semua Ruangan, ATAU Team Teaching di Jadwal Saya)
                      if (isWaliMode ||
                          isSemuaRuanganMode ||
                          s.isTeamTeaching) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.surfaceContainerHighDark
                                : AppColors.surfaceContainerHighLight,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.outlineDark
                                  : AppColors.outlineLight,
                              width: 0.8,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (s.isTeamTeaching) ...[
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.people_alt_rounded,
                                        size: 13,
                                        color: isDark
                                            ? AppColors.primaryDark
                                            : AppColors.primaryLight,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        'Pengampu Bersama (${s.daftarUstadz.length} Ustadz/Ustadzah):',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.bold,
                                          color: isDark
                                              ? AppColors.primaryDark
                                              : AppColors.primaryLight,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: s.daftarUstadz.map((u) {
                                    final isUtama = u.isUtama;
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isUtama
                                            ? (isDark
                                                  ? const Color(0xFF1D281D)
                                                  : const Color(0xFFF0FDF4))
                                            : (isDark
                                                  ? Colors.white.withValues(
                                                      alpha: 0.05,
                                                    )
                                                  : Colors.white),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: isUtama
                                              ? (isDark
                                                    ? AppColors.primaryDark
                                                    : AppColors.primaryLight)
                                              : (isDark
                                                    ? const Color(0xFF263326)
                                                    : const Color(0xFFE2E8F0)),
                                          width: isUtama ? 1.0 : 0.7,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          AppAvatar(
                                            name: u.nama,
                                            imageUrl: u.foto,
                                            radius: 10,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            u.nama,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: isUtama
                                                  ? FontWeight.bold
                                                  : FontWeight.w600,
                                              color: isUtama
                                                  ? (isDark
                                                        ? AppColors.primaryDark
                                                        : AppColors
                                                              .primaryLight)
                                                  : null,
                                            ),
                                          ),
                                          if (isUtama) ...[
                                            const SizedBox(width: 5),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                    vertical: 1,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: isDark
                                                    ? AppColors.primaryDark
                                                    : AppColors.primaryLight,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                'Utama',
                                                style: TextStyle(
                                                  fontSize: 8,
                                                  fontWeight: FontWeight.bold,
                                                  color: isDark
                                                      ? Colors.black
                                                      : Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ] else ...[
                                Row(
                                  children: [
                                    AppAvatar(
                                      name: s.ustadz ?? 'Ustadz',
                                      imageUrl: s.ustadzFoto,
                                      radius: 14,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            s.ustadz ?? 'Pengajar',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (s.kodeUstadz != null &&
                                              s.kodeUstadz != '-') ...[
                                            const SizedBox(height: 1),
                                            Text(
                                              'Kode: ${s.kodeUstadz}',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: isDark
                                                    ? const Color(0xFF8D9387)
                                                    : const Color(0xFF73796E),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),
          ],
        ),
      );

    if (widget.embedded) {
      return listContent;
    }

    return Scaffold(
      appBar: const CustomAppBar(titleText: 'Jadwal Pelajaran'),
      body: listContent,
    );
  }
}
