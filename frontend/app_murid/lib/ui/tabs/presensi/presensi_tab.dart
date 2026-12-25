import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_helper.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../providers/dashboard_provider.dart';
import '../../../providers/presensi_provider.dart';
import '../../widgets/child_switcher_bar.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/glass_card.dart';

class PresensiTab extends StatefulWidget {
  final bool isActive;

  const PresensiTab({super.key, this.isActive = true});

  @override
  State<PresensiTab> createState() => _PresensiTabState();
}

class _PresensiTabState extends State<PresensiTab> {
  int? _lastRequestedAnakId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _ensureLoadedForCurrentChild();
    });
  }

  @override
  void didUpdateWidget(covariant PresensiTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _ensureLoadedForCurrentChild();
      });
    }
  }

  void _ensureLoadedForCurrentChild() {
    if (!widget.isActive) return;
    final selectedAnak = context.read<DashboardProvider>().selectedAnak;
    if (selectedAnak == null) return;
    _lastRequestedAnakId = selectedAnak.id;
    context.read<PresensiProvider>().fetchPresensi(selectedAnak.id);
  }

  void _shiftDate(int days) {
    HapticHelper.selection();
    final presensi = context.read<PresensiProvider>();
    final selectedAnak = context.read<DashboardProvider>().selectedAnak;
    if (selectedAnak != null) {
      final newDate = presensi.selectedDate.add(Duration(days: days));
      presensi.setSelectedDate(newDate, selectedAnak.id);
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final presensi = context.read<PresensiProvider>();
    final selectedAnak = context.read<DashboardProvider>().selectedAnak;
    if (selectedAnak == null) return;

    final picked = await showDatePicker(
      context: context,
      initialDate: presensi.selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null &&
        (picked != presensi.selectedDate || presensi.isFilterSemua)) {
      HapticHelper.light();
      presensi.setSelectedDate(picked, selectedAnak.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dashboard = context.watch<DashboardProvider>();
    final selectedAnak = dashboard.selectedAnak;
    final presensi = context.watch<PresensiProvider>();

    if (selectedAnak == null) {
      _lastRequestedAnakId = null;
      return Scaffold(
        body: dashboard.isLoading
            ? Center(
                child: CircularProgressIndicator(
                  color: isDark
                      ? AppColors.primaryDark
                      : AppColors.primaryLight,
                ),
              )
            : const EmptyStateView(
                icon: Icons.family_restroom_rounded,
                title: 'Pilih Murid Terlebih Dahulu',
                description: 'Silakan pilih profil anak pada menu Beranda.',
              ),
      );
    }

    if (widget.isActive && _lastRequestedAnakId != selectedAnak.id) {
      _lastRequestedAnakId = selectedAnak.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<PresensiProvider>().fetchPresensi(selectedAnak.id);
      });
    }

    final rekap = presensi.rekapPresensi;

    return Scaffold(
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      appBar: const CustomAppBar(
        titleText: 'Presensi Murid',
        subtitleText: 'Rekapitulasi Kehadiran & Izin Madrasah',
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // Multi-Child Switcher
            const ChildSwitcherBar(),

            Expanded(
              child: presensi.isLoading && rekap == null
                  ? Center(
                      child: CircularProgressIndicator(
                        color: isDark
                            ? AppColors.primaryDark
                            : AppColors.primaryLight,
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () async {
                        HapticHelper.light();
                        await presensi.fetchPresensi(
                          selectedAnak.id,
                          force: true,
                        );
                      },
                      color: isDark
                          ? AppColors.primaryDark
                          : AppColors.primaryLight,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                        children: [
                          // Card Statistik Persentase Kehadiran
                          GlassCard(
                            padding: const EdgeInsets.all(20),
                            borderRadius: 24,
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    // Circular Percentage Box
                                    Container(
                                      width: 64,
                                      height: 64,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isDark
                                            ? AppColors.primaryDark.withValues(
                                                alpha: 0.15,
                                              )
                                            : AppColors.primaryLight.withValues(
                                                alpha: 0.1,
                                              ),
                                        border: Border.all(
                                          color: isDark
                                              ? AppColors.primaryDark
                                              : AppColors.primaryLight,
                                          width: 3,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${rekap?.persentaseHadir.toInt() ?? 0}%',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            color: isDark
                                                ? AppColors.primaryDark
                                                : AppColors.primaryLight,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Tingkat Kehadiran',
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w900,
                                              color: isDark
                                                  ? Colors.white
                                                  : Colors.black87,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Total Sesi Terlaksana: ${rekap?.totalSesi ?? 0} Sesi',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: isDark
                                                  ? Colors.white60
                                                  : Colors.black54,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                const Divider(height: 1),
                                const SizedBox(height: 14),

                                // Grid Status (Hadir, Sakit, Izin, Alpha)
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildPresensiStatBox(
                                        label: 'Hadir',
                                        count: rekap?.hadir ?? 0,
                                        color: const Color(0xFF10B981),
                                        isDark: isDark,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _buildPresensiStatBox(
                                        label: 'Izin',
                                        count: rekap?.izin ?? 0,
                                        color: AppColors.skyBlueAccent,
                                        isDark: isDark,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _buildPresensiStatBox(
                                        label: 'Sakit',
                                        count: rekap?.sakit ?? 0,
                                        color: AppColors.amberAccent,
                                        isDark: isDark,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _buildPresensiStatBox(
                                        label: 'Alpha',
                                        count: rekap?.alpha ?? 0,
                                        color: AppColors.roseDanger,
                                        isDark: isDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Date Switcher Bar (Filter Tanggal seperti pada app_ustadz)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF162016)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFF263326)
                                    : const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(Icons.chevron_left_rounded),
                                  onPressed: () => _shiftDate(-1),
                                  tooltip: 'Hari Sebelumnya',
                                ),
                                GestureDetector(
                                  onTap: () => _pickDate(context),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.calendar_today_rounded,
                                        size: 14,
                                        color: isDark
                                            ? AppColors.primaryDark
                                            : AppColors.primaryLight,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        presensi.isFilterSemua
                                            ? 'Semua Riwayat Presensi'
                                            : DateHelper.formatIndonesian(
                                                presensi.selectedDate,
                                              ),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(Icons.chevron_right_rounded),
                                  onPressed: () => _shiftDate(1),
                                  tooltip: 'Hari Berikutnya',
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  presensi.isFilterSemua
                                      ? 'SEMUA RIWAYAT PRESENSI'
                                      : 'PRESENSI TANGGAL ${DateHelper.formatIndonesian(presensi.selectedDate).toUpperCase()}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.8,
                                    color: isDark
                                        ? Colors.white60
                                        : Colors.black54,
                                  ),
                                ),
                              ),
                              if (presensi.isLoading)
                                SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: isDark
                                        ? AppColors.primaryDark
                                        : AppColors.primaryLight,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 160),
                            opacity: presensi.isLoading ? 0.45 : 1.0,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (presensi.riwayat.isEmpty &&
                                    rekap?.isLibur == true)
                            GlassCard(
                              padding: const EdgeInsets.all(18),
                              borderRadius: 20,
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: AppColors.amberAccent.withValues(
                                        alpha: 0.15,
                                      ),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Icon(
                                      Icons.beach_access_rounded,
                                      color: AppColors.amberAccent,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Hari Libur / Tidak Ada KBM',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: isDark
                                                ? Colors.white
                                                : Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          rekap?.keteranganLibur ??
                                              'Libur rutin mingguan / kalender madrasah.',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w500,
                                            color: isDark
                                                ? Colors.white60
                                                : Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else if (presensi.riwayat.isEmpty)
                            EmptyStateView(
                              icon: Icons.event_busy_rounded,
                              title: presensi.isFilterSemua
                                  ? 'Belum Ada Riwayat Presensi'
                                  : 'Tidak Ada Jadwal Presensi',
                              description: presensi.isFilterSemua
                                  ? 'Catatan presensi murid akan muncul di sini.'
                                  : 'Tidak ada jadwal pelajaran atau catatan presensi pada ${DateHelper.formatIndonesian(presensi.selectedDate)}.',
                              actionLabel: !presensi.isFilterSemua
                                  ? 'Pilih Tanggal Lain'
                                  : null,
                              onActionTap: !presensi.isFilterSemua
                                  ? () => _pickDate(context)
                                  : null,
                            )
                          else
                            ...presensi.riwayat.map((p) {
                              final subInfoParts = <String>[
                                if (p.jamKe != null && p.jamKe!.isNotEmpty)
                                  p.jamKe!,
                                if (p.ustadz != null && p.ustadz!.isNotEmpty)
                                  p.ustadz!,
                              ];
                              final subtitleLine = subInfoParts.isNotEmpty
                                  ? subInfoParts.join(' • ')
                                  : '${p.hari}, ${p.tanggal}';
                              final waktuLine =
                                  (p.waktu != null && p.waktu!.isNotEmpty)
                                  ? p.waktu!
                                  : null;

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: GlassCard(
                                  padding: const EdgeInsets.all(14),
                                  borderRadius: 18,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: p.isKegiatan
                                              ? const Color(
                                                  0xFF6366F1,
                                                ).withValues(alpha: 0.14)
                                              : p.isUjian
                                              ? AppColors.amberAccent
                                                    .withValues(alpha: 0.14)
                                              : !p.isTerinput
                                              ? (isDark
                                                    ? Colors.white.withValues(
                                                        alpha: 0.06,
                                                      )
                                                    : Colors.black.withValues(
                                                        alpha: 0.04,
                                                      ))
                                              : (isDark
                                                        ? AppColors.primaryDark
                                                        : AppColors
                                                              .primaryLight)
                                                    .withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Icon(
                                          p.isKegiatan
                                              ? ((p.jamKe ?? '').contains(
                                                      'Harian',
                                                    )
                                                    ? Icons
                                                          .event_available_rounded
                                                    : Icons.celebration_rounded)
                                              : p.isUjian
                                              ? Icons.assignment_outlined
                                              : !p.isTerinput
                                              ? Icons.schedule_rounded
                                              : Icons.menu_book_rounded,
                                          size: 18,
                                          color: p.isKegiatan
                                              ? const Color(0xFF6366F1)
                                              : p.isUjian
                                              ? AppColors.amberAccent
                                              : !p.isTerinput
                                              ? (isDark
                                                    ? Colors.white54
                                                    : Colors.black45)
                                              : (isDark
                                                    ? AppColors.primaryDark
                                                    : AppColors.primaryLight),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (p.isKegiatan || p.isUjian) ...[
                                              Container(
                                                margin: const EdgeInsets.only(
                                                  bottom: 3,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 1.5,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      (p.isKegiatan
                                                              ? const Color(
                                                                  0xFF6366F1,
                                                                )
                                                              : AppColors
                                                                    .amberAccent)
                                                          .withValues(
                                                            alpha: 0.15,
                                                          ),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  p.isKegiatan
                                                      ? ((p.kategoriKegiatan !=
                                                                    null &&
                                                                p.kategoriKegiatan!
                                                                    .trim()
                                                                    .isNotEmpty)
                                                            ? p.kategoriKegiatan!
                                                            : 'Kegiatan')
                                                      : 'Ujian',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.w800,
                                                    color: p.isKegiatan
                                                        ? const Color(
                                                            0xFF6366F1,
                                                          )
                                                        : AppColors.amberAccent,
                                                  ),
                                                ),
                                              ),
                                            ],
                                            Text(
                                              p.mapel,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w800,
                                                color: isDark
                                                    ? Colors.white
                                                    : Colors.black87,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              subtitleLine,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w500,
                                                color: isDark
                                                    ? Colors.white54
                                                    : Colors.black54,
                                              ),
                                            ),
                                            if (waktuLine != null) ...[
                                              const SizedBox(height: 1),
                                              Text(
                                                waktuLine,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w600,
                                                  color: isDark
                                                      ? Colors.white38
                                                      : Colors.black45,
                                                ),
                                              ),
                                            ],
                                            if (p.keterangan != null &&
                                                p.keterangan!
                                                    .trim()
                                                    .isNotEmpty) ...[
                                              const SizedBox(height: 2),
                                              Text(
                                                p.keterangan!,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 10.5,
                                                  fontStyle: FontStyle.italic,
                                                  color: isDark
                                                      ? Colors.white54
                                                      : Colors.black54,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      _buildStatusBadge(p.status, isDark),
                                    ],
                                  ),
                                ),
                              );
                            }),
                              ],
                            ),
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

  Widget _buildPresensiStatBox({
    required String label,
    required int count,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status, bool isDark) {
    Color bg = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);
    Color text = isDark ? Colors.white60 : Colors.black54;

    if (status == 'Hadir') {
      bg = const Color(0xFF10B981).withValues(alpha: 0.15);
      text = const Color(0xFF10B981);
    } else if (status == 'Izin') {
      bg = AppColors.skyBlueAccent.withValues(alpha: 0.15);
      text = AppColors.skyBlueAccent;
    } else if (status == 'Sakit') {
      bg = AppColors.amberAccent.withValues(alpha: 0.15);
      text = const Color(0xFFD97706);
    } else if (status == 'Alpha') {
      bg = AppColors.roseDanger.withValues(alpha: 0.15);
      text = AppColors.roseDanger;
    } else if (status == 'Dispensasi') {
      bg = const Color(0xFF8B5CF6).withValues(alpha: 0.15);
      text = const Color(0xFF8B5CF6);
    } else if (status == 'Bebas KBM') {
      bg = AppColors.amberAccent.withValues(alpha: 0.14);
      text = const Color(0xFFD97706);
    } else if (status == 'Belum Diinput') {
      bg = isDark
          ? Colors.white.withValues(alpha: 0.09)
          : const Color(0xFFF1F5F9);
      text = isDark ? Colors.white70 : const Color(0xFF64748B);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: status == 'Belum Diinput'
            ? Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.14)
                    : const Color(0xFFCBD5E1),
              )
            : null,
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: text,
        ),
      ),
    );
  }
}
