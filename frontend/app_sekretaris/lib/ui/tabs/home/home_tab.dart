import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../data/models/dashboard_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/dashboard_provider.dart';
import '../../../providers/presensi_provider.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/schedule_card.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/signal_indicator_widget.dart';
import '../murid/anggota_ruangan_screen.dart';
import '../pelanggaran/pelanggaran_ruangan_screen.dart';
import '../presensi/form_presensi_screen.dart';
import 'detail_pengumuman_screen.dart';
import 'kalendar_screen.dart';
import 'pengumuman_screen.dart';

class HomeTab extends StatefulWidget {
  final VoidCallback? onNavigateToPresensiMurid;
  final VoidCallback? onNavigateToPresensiUstadz;
  final VoidCallback? onNavigateToKas;
  final VoidCallback? onNavigateToNonSpp;
  final VoidCallback? onNavigateToSpp;
  final VoidCallback? onNavigateToJadwalPelajaran;
  final VoidCallback? onNavigateToJadwalUjian;

  const HomeTab({
    super.key,
    this.onNavigateToPresensiMurid,
    this.onNavigateToPresensiUstadz,
    this.onNavigateToKas,
    this.onNavigateToNonSpp,
    this.onNavigateToSpp,
    this.onNavigateToJadwalPelajaran,
    this.onNavigateToJadwalUjian,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDashboard();
    });
  }

  Future<void> _loadDashboard() async {
    final dash = context.read<DashboardProvider>();
    final auth = context.read<AuthProvider>();
    await Future.wait([dash.fetchDashboard(), auth.fetchProfile()]);
  }

  void _openAnggotaRuangan() {
    HapticHelper.light();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AnggotaRuanganScreen()),
    );
  }

  Color _parseHexColor(String? hex, Color fallback) {
    if (hex == null || hex.trim().isEmpty) return fallback;
    final clean = hex.trim().replaceAll('#', '');
    if (clean.length == 6) {
      final value = int.tryParse('FF$clean', radix: 16);
      if (value != null) return Color(value);
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final auth = context.watch<AuthProvider>();
    final dashProvider = context.watch<DashboardProvider>();
    final user = auth.user;
    final data = dashProvider.dashboardData;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final roomColor = _parseHexColor(user?.kodeWarnaTingkat, primaryColor);
    final isExamMode =
        data != null &&
        !data.isLiburHariIni &&
        (data.isUjianHariIni ||
            data.isUjianImniHariIni ||
            data.jadwalUjianHariIniList.isNotEmpty);

    final bottomPadding = MediaQuery.of(context).padding.bottom + 100;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _loadDashboard,
          color: primaryColor,
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, 12, 16, bottomPadding),
            children: [
              // 1. Header Sambutan Sekretaris Ruangan
              Row(
                children: [
                  AppAvatar(
                    imageUrl: user?.photo,
                    name: user?.name ?? 'Sekretaris',
                    radius: 23,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                user?.name ?? 'Sekretaris Ruangan',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: roomColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: roomColor.withValues(alpha: 0.3),
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                'Sekretaris ${user?.ruanganSekretaris ?? ''}',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : roomColor,
                                ),
                              ),
                            ),
                            if (user?.nism != null && user!.nism!.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              Text(
                                'NISM ${user.nism}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SignalIndicatorWidget(),
                ],
              ),
              const SizedBox(height: 16),

              // 2. Kartu Identitas Ruangan Binaan & Statistik Ringkas
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: roomColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.meeting_room_rounded,
                            color: roomColor,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${user?.ruanganSekretaris ?? '-'} (${user?.levelSekretaris ?? '-'})',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Wali Ruangan: ${user?.waliRuanganNama ?? '-'}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                          color: roomColor.withValues(alpha: 0.14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: roomColor.withValues(alpha: 0.28),
                              width: 0.8,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: _openAnggotaRuangan,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.groups_rounded,
                                    size: 15,
                                    color: isDark ? Colors.white : roomColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Anggota',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isDark ? Colors.white : roomColor,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 15,
                                    color: isDark ? Colors.white : roomColor,
                                  ),
                                ],
                              ),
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
                    Row(
                      children: [
                        _buildMiniStatTile(
                          label: 'Murid Aktif',
                          value: '${data?.totalMuridWali ?? 0}',
                          icon: Icons.groups_rounded,
                          color: primaryColor,
                          onTap: _openAnggotaRuangan,
                        ),
                        const SizedBox(width: 8),
                        _buildMiniStatTile(
                          label: isExamMode ? 'Ujian Hari Ini' : 'Sesi Hari Ini',
                          value:
                              '${isExamMode ? data.jadwalUjianHariIniList.length : (data?.jadwalHariIni ?? 0)}',
                          icon: isExamMode
                              ? Icons.assignment_rounded
                              : Icons.schedule_rounded,
                          color: const Color(0xFF0284C7),
                        ),
                        const SizedBox(width: 8),
                        _buildMiniStatTile(
                          label: 'Presensi Selesai',
                          value: '${data?.presensiSelesaiHariIni ?? 0}',
                          icon: Icons.check_circle_rounded,
                          color: const Color(0xFF16A34A),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 3. Banner Status Khusus (Libur / Masa Ujian)
              if (data != null && data.isLiburHariIni) ...[
                _buildStatusBanner(
                  isDark: isDark,
                  icon: Icons.beach_access_rounded,
                  color: AppColors.amberAccent,
                  title: 'Hari Libur / Bebas KBM',
                  subtitle:
                      data.keteranganLiburHariIni ??
                      'Kegiatan belajar mengajar reguler diliburkan hari ini.',
                ),
                const SizedBox(height: 14),
              ] else if (data != null && data.isUjianHariIni) ...[
                _buildStatusBanner(
                  isDark: isDark,
                  icon: data.isUjianImniHariIni
                      ? Icons.school_rounded
                      : Icons.assignment_turned_in_rounded,
                  color: data.isUjianImniHariIni
                      ? AppColors.amberAccent
                      : primaryColor,
                  title: data.isUjianImniHariIni
                      ? 'Masa Ujian IMNI'
                      : 'Masa Ujian Madrasah',
                  subtitle:
                      '${data.namaUjianHariIni ?? 'Ujian berlangsung'}. Presensi KBM reguler dialihkan; lihat jadwal ujian di menu Jadwal.',
                  actionLabel: 'Lihat Jadwal Ujian',
                  onTap: widget.onNavigateToJadwalUjian,
                ),
                const SizedBox(height: 14),
              ],

              // 4. Menu Cepat Sekretaris Ruangan (9 Fitur - Grid 3x3 Seimbang)
              Text(
                'Menu Utama Sekretaris',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.08,
                children: [
                  _buildQuickMenuItem(
                    label: 'Presensi\nMurid',
                    icon: Icons.people_alt_rounded,
                    color: const Color(0xFF16A34A),
                    onTap: () => widget.onNavigateToPresensiMurid?.call(),
                  ),
                  _buildQuickMenuItem(
                    label: 'Presensi\nUstadz',
                    icon: Icons.co_present_rounded,
                    color: const Color(0xFF0D9488),
                    onTap: () => widget.onNavigateToPresensiUstadz?.call(),
                  ),
                  _buildQuickMenuItem(
                    label: 'Kas\nRuangan',
                    icon: Icons.account_balance_wallet_rounded,
                    color: const Color(0xFF0284C7),
                    onTap: () => widget.onNavigateToKas?.call(),
                  ),
                  _buildQuickMenuItem(
                    label: 'Tagihan\nNon-SPP',
                    icon: Icons.receipt_long_rounded,
                    color: const Color(0xFFD97706),
                    onTap: () => widget.onNavigateToNonSpp?.call(),
                  ),
                  _buildQuickMenuItem(
                    label: 'Lihat\nSPP',
                    icon: Icons.calendar_month_rounded,
                    color: const Color(0xFF7C3AED),
                    onTap: () => widget.onNavigateToSpp?.call(),
                  ),
                  _buildQuickMenuItem(
                    label: 'Pelanggaran\n& Poin',
                    icon: Icons.gavel_rounded,
                    color: AppColors.roseDanger,
                    onTap: () {
                      HapticHelper.light();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PelanggaranRuanganScreen(),
                        ),
                      );
                    },
                  ),
                  _buildQuickMenuItem(
                    label: 'Jadwal\nPelajaran',
                    icon: Icons.menu_book_rounded,
                    color: const Color(0xFF2563EB),
                    onTap: () => widget.onNavigateToJadwalPelajaran?.call(),
                  ),
                  _buildQuickMenuItem(
                    label: 'Jadwal\nUjian',
                    icon: Icons.assignment_rounded,
                    color: const Color(0xFFDB2777),
                    onTap: () => widget.onNavigateToJadwalUjian?.call(),
                  ),
                  _buildQuickMenuItem(
                    label: 'Kalender\nAgenda',
                    icon: Icons.event_note_rounded,
                    color: const Color(0xFF059669),
                    onTap: () {
                      HapticHelper.light();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const KalendarScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 5. Jadwal Kelas / Jadwal IMNI & Ujian Hari Ini (Ruangan Binaan)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isExamMode
                        ? (data.isUjianImniHariIni
                              ? 'Jadwal Ujian IMNI Hari Ini'
                              : 'Jadwal Ujian Hari Ini')
                        : 'Jadwal Kelas Hari Ini',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextButton(
                    onPressed: isExamMode
                        ? widget.onNavigateToJadwalUjian
                        : widget.onNavigateToPresensiMurid,
                    child: Text(
                      isExamMode ? 'Lihat Semua' : 'Semua Sesi',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              if (dashProvider.isLoading && data == null)
                const ShimmerLoadingList(count: 3, height: 95)
              else if (isExamMode)
                if (data.jadwalUjianHariIniList.isEmpty)
                  GlassCard(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Icon(
                          data.isUjianImniHariIni
                              ? Icons.school_rounded
                              : Icons.assignment_turned_in_rounded,
                          color: data.isUjianImniHariIni
                              ? AppColors.amberAccent
                              : primaryColor,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Tidak ada mata pelajaran ujian terjadwal hari ini pada periode ${data.namaUjianHariIni ?? 'ujian'}.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...data.jadwalUjianHariIniList.map(
                    (exam) => _buildExamScheduleCard(
                      context,
                      exam: exam,
                      isDark: isDark,
                      primaryColor: primaryColor,
                      onTap: () => widget.onNavigateToJadwalUjian?.call(),
                    ),
                  )
              else if (data == null || data.jadwalHariIniList.isEmpty)
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Icon(
                        Icons.event_available_rounded,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          data?.isLiburHariIni == true
                              ? 'Tidak ada KBM hari ini karena libur.'
                              : 'Tidak ada jadwal pelajaran reguler hari ini di ruangan binaan.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...data.jadwalHariIniList.map(
                  (item) => ScheduleCard(
                    item: item,
                    onAbsenTap: () async {
                      final presensiProvider = context.read<PresensiProvider>();
                      final res = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FormPresensiScreen(
                            jadwalId: item.id,
                            mapel: item.mapel,
                            ruangan: item.kelas,
                            jam: item.jam,
                            tanggal: DateTime.now(),
                            isBadal: false,
                          ),
                        ),
                      );
                      if (res == true && mounted) {
                        _loadDashboard();
                        presensiProvider.fetchSesi();
                      }
                    },
                    onPresensiGuruTap: () =>
                        widget.onNavigateToPresensiUstadz?.call(),
                    onUjianTap: () => widget.onNavigateToJadwalUjian?.call(),
                  ),
                ),

              const SizedBox(height: 18),

              // 6. Pengumuman Terbaru
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pengumuman Madrasah',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PengumumanScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Lihat Semua',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              if (data != null && data.pengumumanList.isEmpty)
                GlassCard(
                  padding: const EdgeInsets.all(18),
                  child: Text(
                    'Belum ada pengumuman aktif saat ini.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else if (data != null)
                ...data.pengumumanList.take(3).map(
                  (p) => _buildPengumumanTile(context, p, colorScheme),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExamScheduleCard(
    BuildContext context, {
    required JadwalUjianHariIniItem exam,
    required bool isDark,
    required Color primaryColor,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent = exam.isUjianImni ? AppColors.amberAccent : primaryColor;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.3),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.access_time_rounded, size: 12, color: accent),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          exam.jam,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: accent,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.2 : 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  exam.tipeUjian,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            exam.namaMapel,
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            '${exam.namaUjian} • Ruang ${exam.namaRuangan}',
            style: TextStyle(
              fontSize: 11.5,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 13,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Pengawas: ${exam.peranPengawas}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStatTile({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tileColor = color.withValues(alpha: isDark ? 0.14 : 0.08);
    final tileContent = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );

    if (onTap == null) {
      return Expanded(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tileColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: tileContent,
        ),
      );
    }

    return Expanded(
      child: Material(
        color: tileColor,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: tileContent),
      ),
    );
  }

  Widget _buildStatusBanner({
    required bool isDark,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    String? actionLabel,
    VoidCallback? onTap,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.35,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                if (actionLabel != null && onTap != null) ...[
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: onTap,
                    child: Text(
                      '$actionLabel →',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickMenuItem({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return M3ScaleOnPress(
      onTap: () {
        HapticHelper.light();
        onTap();
      },
      borderRadius: BorderRadius.circular(18),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        borderRadius: 18,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                height: 1.15,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPengumumanTile(
    BuildContext context,
    PengumumanItem item,
    ColorScheme colorScheme,
  ) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailPengumumanScreen(pengumuman: item),
          ),
        );
      },
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.campaign_rounded,
              color: colorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.judul,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  item.konten,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
