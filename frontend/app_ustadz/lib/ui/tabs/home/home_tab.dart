import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:mdt_hidayatus_shibyan_mobile/ui/widgets/app_icon.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/dashboard_model.dart';
import '../../../data/models/presensi_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/dashboard_provider.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/notification_bell_button.dart';
import '../../widgets/schedule_card.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/signal_indicator_widget.dart';
import '../akademik/jadwal_pelajaran_screen.dart';
import '../akademik/mata_pelajaran_screen.dart';
import '../kas/kas_ruangan_screen.dart';
import '../murid/direktori_murid_screen.dart';
import '../pelanggaran/referensi_pelanggaran_screen.dart';
import '../presensi/form_presensi_screen.dart';
import '../presensi/badal_presensi_screen.dart';
import '../tagihan/tagihan_screen.dart';
import '../tabungan/tabungan_screen.dart';
import '../akun/pengingat_bel_screen.dart';
import '../laporan/laporan_pengampu_screen.dart';
import '../laporan/laporan_ruangan_screen.dart';
import 'kalendar_screen.dart';
import 'pengumuman_screen.dart';
import 'detail_pengumuman_screen.dart';
import '../catatan/catatan_ustadz_screen.dart';
import '../../../providers/panitia_imni_provider.dart';
import '../../../providers/panitia_ikhtibar_provider.dart';
import '../../../providers/presensi_provider.dart';
import '../../../providers/presensi_ujian_provider.dart';
import '../presensi/checkin_ustadz_sheet.dart';
import '../panitia_imni/pembayaran_imni_screen.dart';
import '../panitia_imni/pengeluaran_imni_screen.dart';
import '../panitia_imni/presensi_imni_screen.dart';
import '../panitia_imni/nilai_imni_screen.dart';
import '../panitia_ikhtibar/kasir_ikhtibar_screen.dart';
import '../panitia_ikhtibar/laporan_ikhtibar_screen.dart';
import '../panitia_ikhtibar/pengeluaran_spj_ikhtibar_screen.dart';
import '../panitia_ikhtibar/evaluasi_ikhtibar_screen.dart';
import '../../../core/storage/storage_service.dart';
import 'widgets/customizable_menu_grid.dart';

class HomeTab extends StatefulWidget {
  final VoidCallback? onNavigateToPresensiGuru;
  final VoidCallback? onNavigateToPresensiMurid;
  final void Function({int subTabIndex})? onNavigateToUjian;

  const HomeTab({
    super.key,
    this.onNavigateToPresensiGuru,
    this.onNavigateToPresensiMurid,
    this.onNavigateToUjian,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  bool _isRefreshing = false;
  bool _isCustomizingMenu = false;
  Map<String, QuickMenuSize> _menuSizes = {};
  List<String> _pinnedMenuIds = [];

  static const List<String> _defaultMenuCepatOrder = [
    'kalender',
    'jadwal',
    'mapel',
    'pelanggaran',
    'catatan',
    'pengumuman',
    'laporan',
    'tabungan',
    'badal',
    'pengingat_bel',
  ];

  static const List<String> _defaultWaliRuanganOrder = [
    'wali_kas',
    'wali_tagihan',
    'wali_murid',
    'wali_laporan',
  ];

  static const List<String> _defaultPanitiaImniOrder = [
    'imni_tagihan',
    'imni_pengeluaran',
    'imni_presensi',
    'imni_nilai',
  ];

  static const List<String> _defaultPanitiaIkhtibarOrder = [
    'ikhtibar_kasir',
    'ikhtibar_laporan',
    'ikhtibar_spj',
    'ikhtibar_evaluasi',
  ];

  List<String> _menuCepatOrder = List.from(_defaultMenuCepatOrder);
  List<String> _waliRuanganOrder = List.from(_defaultWaliRuanganOrder);
  List<String> _panitiaImniOrder = List.from(_defaultPanitiaImniOrder);
  List<String> _panitiaIkhtibarOrder = List.from(_defaultPanitiaIkhtibarOrder);

  @override
  void initState() {
    super.initState();
    _loadMenuPreferences();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().fetchDashboard();
    });
  }

  void _loadMenuPreferences() {
    final rawMap = StorageService.getMenuSizes();
    if (rawMap.isNotEmpty) {
      _menuSizes = rawMap.map(
        (key, value) => MapEntry(key, QuickMenuSizeExt.fromCode(value)),
      );
    }

    _pinnedMenuIds = StorageService.getPinnedMenus();

    final savedCepat = StorageService.getMenuOrder('cepat');
    if (savedCepat != null && savedCepat.isNotEmpty) {
      _menuCepatOrder = List.from(savedCepat);
      for (final id in _defaultMenuCepatOrder) {
        if (!_menuCepatOrder.contains(id)) _menuCepatOrder.add(id);
      }
    }

    final savedWali = StorageService.getMenuOrder('wali');
    if (savedWali != null && savedWali.isNotEmpty) {
      _waliRuanganOrder = List.from(savedWali);
      for (final id in _defaultWaliRuanganOrder) {
        if (!_waliRuanganOrder.contains(id)) _waliRuanganOrder.add(id);
      }
    }

    final savedImni = StorageService.getMenuOrder('imni');
    if (savedImni != null && savedImni.isNotEmpty) {
      _panitiaImniOrder = List.from(savedImni);
      for (final id in _defaultPanitiaImniOrder) {
        if (!_panitiaImniOrder.contains(id)) _panitiaImniOrder.add(id);
      }
    }

    final savedIkhtibar = StorageService.getMenuOrder('ikhtibar');
    if (savedIkhtibar != null && savedIkhtibar.isNotEmpty) {
      _panitiaIkhtibarOrder = List.from(savedIkhtibar);
      for (final id in _defaultPanitiaIkhtibarOrder) {
        if (!_panitiaIkhtibarOrder.contains(id)) _panitiaIkhtibarOrder.add(id);
      }
    }
  }

  void _handleResizeMenu(String id, QuickMenuSize newSize) {
    setState(() {
      _menuSizes[id] = newSize;
    });
    final rawMap = _menuSizes.map((k, v) => MapEntry(k, v.code));
    StorageService.saveMenuSizes(rawMap);
  }

  void _handleTogglePin(String id) {
    HapticHelper.medium();
    setState(() {
      if (_pinnedMenuIds.contains(id)) {
        _pinnedMenuIds.remove(id);
      } else {
        _pinnedMenuIds.add(id);
      }
    });
    StorageService.savePinnedMenus(_pinnedMenuIds);
  }

  void _handleReorderPinnedMenu(String fromId, String toId) {
    setState(() {
      final oldIndex = _pinnedMenuIds.indexOf(fromId);
      final newIndex = _pinnedMenuIds.indexOf(toId);
      if (oldIndex != -1 && newIndex != -1) {
        final item = _pinnedMenuIds.removeAt(oldIndex);
        _pinnedMenuIds.insert(newIndex, item);
      }
    });
    StorageService.savePinnedMenus(_pinnedMenuIds);
  }

  void _handleReorderMenuCepat(String fromId, String toId) {
    setState(() {
      final oldIndex = _menuCepatOrder.indexOf(fromId);
      final newIndex = _menuCepatOrder.indexOf(toId);
      if (oldIndex != -1 && newIndex != -1) {
        final item = _menuCepatOrder.removeAt(oldIndex);
        _menuCepatOrder.insert(newIndex, item);
      }
    });
    StorageService.saveMenuOrder('cepat', _menuCepatOrder);
  }

  void _handleReorderWaliRuangan(String fromId, String toId) {
    setState(() {
      final oldIndex = _waliRuanganOrder.indexOf(fromId);
      final newIndex = _waliRuanganOrder.indexOf(toId);
      if (oldIndex != -1 && newIndex != -1) {
        final item = _waliRuanganOrder.removeAt(oldIndex);
        _waliRuanganOrder.insert(newIndex, item);
      }
    });
    StorageService.saveMenuOrder('wali', _waliRuanganOrder);
  }

  void _handleReorderPanitiaImni(String fromId, String toId) {
    setState(() {
      final oldIndex = _panitiaImniOrder.indexOf(fromId);
      final newIndex = _panitiaImniOrder.indexOf(toId);
      if (oldIndex != -1 && newIndex != -1) {
        final item = _panitiaImniOrder.removeAt(oldIndex);
        _panitiaImniOrder.insert(newIndex, item);
      }
    });
    StorageService.saveMenuOrder('imni', _panitiaImniOrder);
  }

  void _handleReorderPanitiaIkhtibar(String fromId, String toId) {
    setState(() {
      final oldIndex = _panitiaIkhtibarOrder.indexOf(fromId);
      final newIndex = _panitiaIkhtibarOrder.indexOf(toId);
      if (oldIndex != -1 && newIndex != -1) {
        final item = _panitiaIkhtibarOrder.removeAt(oldIndex);
        _panitiaIkhtibarOrder.insert(newIndex, item);
      }
    });
    StorageService.saveMenuOrder('ikhtibar', _panitiaIkhtibarOrder);
  }

  void _handleResetMenuPreferences() {
    HapticHelper.medium();
    setState(() {
      _menuSizes.clear();
      _pinnedMenuIds.clear();
      _menuCepatOrder = List.from(_defaultMenuCepatOrder);
      _waliRuanganOrder = List.from(_defaultWaliRuanganOrder);
      _panitiaImniOrder = List.from(_defaultPanitiaImniOrder);
      _panitiaIkhtibarOrder = List.from(_defaultPanitiaIkhtibarOrder);
    });
    StorageService.clearMenuSizes();
    StorageService.clearPinnedMenus();
    StorageService.clearMenuOrder();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Tata letak, pin, dan ukuran menu dikembalikan ke default',
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _toggleCustomizingMenu() {
    HapticHelper.selection();
    setState(() {
      _isCustomizingMenu = !_isCustomizingMenu;
    });
  }

  Future<void> _refreshData() async {
    if (_isRefreshing) return;
    setState(() {
      _isRefreshing = true;
    });
    HapticHelper.light();

    try {
      final currentUser = context.read<AuthProvider>().user;
      await Future.wait([
        context.read<DashboardProvider>().fetchDashboard(),
        context.read<AuthProvider>().fetchProfile(),
        if (currentUser != null && currentUser.id > 0)
          context.read<PanitiaIkhtibarProvider>().checkEvaluasiNotifications(
            userId: currentUser.id,
          ),
      ]);
      if (!mounted) return;
      HapticHelper.medium();
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              AppIcon(icon: HugeIcons.strokeRoundedCheckmarkCircle02, color: Colors.white, size: 18),
              SizedBox(width: 10),
              Text(
                'Data aplikasi berhasil diperbarui',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? AppColors.primaryDark
              : AppColors.primaryLight,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui data: $e'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    }
  }

  Future<void> _handlePresensiGuru(JadwalHariIniItem j) async {
    HapticHelper.light();
    final today = DateTime.now();

    if (j.isEvent) {
      final sesiEvent = SesiPresensiUstadzItem(
        jadwalId: j.id,
        jamKe: j.sesi ?? j.jamKe,
        jam: j.jam,
        mapel: '${j.namaKegiatan ?? j.mapel} (${j.sesi ?? j.jamKe})',
        ruangan: j.kelas,
        guruPengajar: j.guru ?? 'Ustadz',
        sudahCheckin: j.sudahAbsenUstadz,
        status: j.sudahAbsenUstadz ? j.statusPresensiUstadz : 'Hadir',
        isEvent: true,
        kalendarPendidikanId: j.kalendarPendidikanId,
        sesi: j.sesi ?? j.jamKe,
        namaKegiatan: j.namaKegiatan ?? j.mapel,
      );
      await CheckinUstadzSheet.show(context, sesiEvent, today);
      if (!mounted) return;
      context.read<DashboardProvider>().fetchDashboard();
      return;
    }

    final presensiP = context.read<PresensiProvider>();
    if (presensiP.sesiUstadzList.isEmpty || presensiP.isEventUstadz) {
      await presensiP.fetchSesiUstadz();
    }
    if (!mounted) return;
    final matching = presensiP.sesiUstadzList
        .where((s) => !s.isEvent && s.jadwalId == j.id)
        .firstOrNull;
    if (matching != null) {
      await CheckinUstadzSheet.show(context, matching, today);
      if (!mounted) return;
      context.read<DashboardProvider>().fetchDashboard();
    } else {
      widget.onNavigateToPresensiGuru?.call();
    }
  }

  Future<void> _handleAbsenMurid(JadwalHariIniItem j) async {
    HapticHelper.light();
    final isWali = context.read<AuthProvider>().user?.isWaliRuangan ?? false;
    if (!isWali) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Hanya Wali Ruangan yang dapat menginput presensi murid pada hari efektif.',
          ),
          backgroundColor: AppColors.amberAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    final today = DateTime.now();
    await ResponsiveLayout.openFormScreen(
      context,
      maxWidth: 620,
      builder: (_) => j.isEvent
          ? FormPresensiScreen(
              isEvent: true,
              kalendarId: j.kalendarPendidikanId,
              ruanganId: j.ruanganId,
              sesi: j.sesi ?? j.jamKe,
              mapel: j.namaKegiatan ?? j.mapel,
              ruangan: j.kelas,
              jam: 'Sesi ${j.sesi ?? j.jamKe}',
              tanggal: today,
              sudahAbsen: j.sudahAbsenMurid,
            )
          : FormPresensiScreen(
              jadwalId: j.id,
              mapel: j.mapel,
              ruangan: j.kelas,
              jam: j.jam,
              tanggal: today,
              sudahAbsen: j.sudahAbsenMurid,
            ),
    );
    if (!mounted) return;
    context.read<DashboardProvider>().fetchDashboard();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final user = context.watch<AuthProvider>().user;
    final dashboard = context.watch<DashboardProvider>();

    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          final hPad = ResponsiveLayout.horizontalPadding(maxWidth);
          final isWide = maxWidth >= 860;

          final pengumumanSection = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      AppIcon(
                        icon: HugeIcons.strokeRoundedMegaphone01,
                        size: 19,
                        color: isDark
                            ? AppColors.primaryDark
                            : AppColors.primaryLight,
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Pengumuman Terkini',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (dashboard.isLoading)
                const ShimmerLoadingList(count: 2, height: 85)
              else if (dashboard.dashboardData?.pengumumanList.isEmpty ?? true)
                GlassCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppIcon(
                          icon: HugeIcons.strokeRoundedInformationCircle,
                          size: 18,
                          color: isDark
                              ? const Color(0xFF8D9387)
                              : const Color(0xFF73796E),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Belum ada pengumuman baru saat ini.',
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
                )
              else
                ...dashboard.dashboardData!.pengumumanList.map(
                  (p) => _buildPengumumanCard(context, p, isDark),
                ),
            ],
          );

          final isEventToday = dashboard.dashboardData?.isEventHariIni ?? false;
          final eventInfoToday = dashboard.dashboardData?.eventInfoHariIni;

          final jadwalSection = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      AppIcon(
                        icon: isEventToday
                            ? HugeIcons.strokeRoundedParty
                            : HugeIcons.strokeRoundedCalendarCheckOut01,
                        size: 19,
                        color: isDark
                            ? AppColors.primaryDark
                            : AppColors.primaryLight,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isEventToday
                            ? 'Agenda Kegiatan Hari Ini'
                            : 'Jadwal Mengajar Hari Ini',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (isEventToday)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color:
                            (isDark
                                    ? AppColors.primaryDark
                                    : AppColors.primaryLight)
                                .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        eventInfoToday?.tipePresensi == 'multi_sesi'
                            ? 'Multi Sesi'
                            : 'Hari Efektif',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.primaryDark
                              : AppColors.primaryLight,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (dashboard.isLoading)
                const ShimmerLoadingList(count: 2)
              else if (dashboard.dashboardData?.isLiburHariIni ?? false)
                GlassCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF382305)
                              : const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const AppIcon(
                          icon: HugeIcons.strokeRoundedBeach,
                          size: 24,
                          color: AppColors.amberAccent,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hari Ini Libur KBM',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF92400E),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              dashboard.dashboardData?.keteranganLiburHariIni ??
                                  'Kegiatan Belajar Mengajar Diliburkan',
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
                )
              else if (dashboard.dashboardData?.isUjianHariIni ?? false)
                Builder(
                  builder: (context) {
                    final data = dashboard.dashboardData!;
                    final isImni = data.isUjianImniHariIni;
                    final isPanitia = user?.isPanitiaImni ?? false;
                    final accentColor = colorScheme.primary;
                    return GlassCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: AppIcon(
                                  icon: isImni
                                      ? HugeIcons.strokeRoundedGraduationCap
                                      : HugeIcons.strokeRoundedTaskDone01,
                                  size: 24,
                                  color: accentColor,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isImni
                                          ? 'Kelas Ini Masa Ujian IMNI'
                                          : 'Masa Ujian Madrasah',
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? Colors.white
                                            : colorScheme.onPrimaryContainer,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      data.namaUjianHariIni ??
                                          (isImni
                                              ? 'Ujian IMNI sedang berlangsung'
                                              : 'Ujian Madrasah sedang berlangsung'),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: accentColor,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      isImni
                                          ? 'Presensi KBM reguler untuk kelas akhir ini dialihkan ke Presensi IMNI.'
                                          : 'Presensi KBM reguler dialihkan ke modul Presensi Ujian.',
                                      style: TextStyle(
                                        fontSize: 11.5,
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
                          if (isImni && !isPanitia) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.red.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const AppIcon(
                                    icon: HugeIcons.strokeRoundedSquareLock02,
                                    size: 15,
                                    color: Colors.redAccent,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Anda bukan panitia — Guru yang bukan panitia IMNI tidak dapat melakukan presensi murid/ustadz di Presensi IMNI.',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? const Color(0xFFFCA5A5)
                                            : const Color(0xFFB91C1C),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                )
              else if (dashboard.dashboardData?.jadwalHariIniList.isEmpty ??
                  true)
                GlassCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      const Center(
                        child: Text(
                          'Tidak ada jadwal mengajar pada hari ini.',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      if (dashboard.dashboardData?.hasActiveImniHariIni ??
                          false) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Info: Kelas akhir (3 TPQ / 6 IBT / 3 TSA) sedang dalam masa Ujian IMNI.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.amberAccent
                                : const Color(0xFFB45309),
                          ),
                        ),
                      ],
                    ],
                  ),
                )
              else ...[
                if (isEventToday && eventInfoToday != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.primaryContainerDark.withValues(
                              alpha: 0.3,
                            )
                          : AppColors.primaryContainerLight.withValues(
                              alpha: 0.55,
                            ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDark
                            ? AppColors.primaryDark.withValues(alpha: 0.4)
                            : AppColors.primaryLight.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color:
                                (isDark
                                        ? AppColors.primaryDark
                                        : AppColors.primaryLight)
                                    .withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: AppIcon(
                            icon: HugeIcons.strokeRoundedParty,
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
                                eventInfoToday.namaKegiatan,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.onPrimaryContainerDark
                                      : AppColors.onPrimaryContainerLight,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${eventInfoToday.kategori} • KBM reguler dialihkan ke presensi kegiatan (${eventInfoToday.tipePresensi == 'multi_sesi' ? 'Multi Sesi' : 'Presensi Harian'})',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? AppColors.primaryDark
                                      : AppColors.primaryLight,
                                ),
                              ),
                              if (eventInfoToday.keterangan != null &&
                                  eventInfoToday.keterangan!
                                      .trim()
                                      .isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  eventInfoToday.keterangan!.trim(),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: isDark
                                        ? const Color(0xFF94A3B8)
                                        : const Color(0xFF475569),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ...dashboard.dashboardData!.jadwalHariIniList.map((j) {
                  final canAbsenMurid =
                      (user?.isWaliRuangan ?? false) &&
                      (dashboard.dashboardData?.canInputPresensiMurid ??
                          true) &&
                      j.canAbsenMurid &&
                      (!j.isEvent || j.ruanganId != null);
                  return ScheduleCard(
                    item: j,
                    isPanitiaImni: user?.isPanitiaImni ?? false,
                    onPresensiGuruTap: () => _handlePresensiGuru(j),
                    onAbsenTap: canAbsenMurid
                        ? () => _handleAbsenMurid(j)
                        : null,
                    onUjianTap: () {
                      HapticHelper.medium();
                      if (j.isUjianImni) {
                        if (user?.isPanitiaImni ?? false) {
                          ResponsiveLayout.openSecondaryPage(
                            context,
                            builder: (_) => const PresensiImniScreen(),
                          );
                        }
                      } else {
                        widget.onNavigateToUjian?.call(subTabIndex: 2);
                      }
                    },
                  );
                }),
              ],
            ],
          );

          return RefreshIndicator(
            onRefresh: _refreshData,
            color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                hPad,
                12,
                hPad,
                ResponsiveLayout.shellBottomPadding(context),
              ),
              child: ResponsiveCenter(
                maxWidth: 1200,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Header Bar: Profile, Salam, & Action Buttons
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        AppAvatar(
                          name: user?.name ?? 'Ustadz',
                          imageUrl: user?.photo,
                          radius: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                user?.name ?? '-',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          (isDark
                                                  ? AppColors.primaryDark
                                                  : AppColors.primaryLight)
                                              .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      (user?.isWaliRuangan == true &&
                                              (user?.ruanganWali?.isNotEmpty ??
                                                  false))
                                          ? 'Wali Ruangan : ${user?.ruanganWali}'
                                          : 'Ustadz',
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
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        const NotificationBellButton(size: 34),
                        const SizedBox(width: 6),
                        const SignalIndicatorWidget(size: 34),
                        const SizedBox(width: 6),
                        Tooltip(
                          message: 'Perbarui & Sinkronisasi Data',
                          child: M3ScaleOnPress(
                            onTap: (_isRefreshing || dashboard.isLoading)
                                ? null
                                : _refreshData,
                            pressedScale: 0.90,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color:
                                    (isDark
                                            ? AppColors.primaryDark
                                            : AppColors.primaryLight)
                                        .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Center(
                                child: _isRefreshing || dashboard.isLoading
                                    ? SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: isDark
                                              ? AppColors.primaryDark
                                              : AppColors.primaryLight,
                                        ),
                                      )
                                    : AppIcon(
                                        icon: HugeIcons.strokeRoundedRefresh,
                                        size: 18,
                                        color: isDark
                                            ? AppColors.primaryDark
                                            : AppColors.primaryLight,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 2. Pengumuman Terkini & Jadwal Mengajar Hari Ini (2 kolom di Tablet Landscape)
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: jadwalSection),
                          const SizedBox(width: 18),
                          Expanded(flex: 5, child: pengumumanSection),
                        ],
                      )
                    else ...[
                      pengumumanSection,
                      const SizedBox(height: 14),
                      jadwalSection,
                    ],

                    // 2.1 Jadwal Mengawas Ujian Hari Ini (IMDA aktif & IMNI TPQ bila ada tugas mengawas)
                    if (!(dashboard.dashboardData?.isLiburHariIni ?? false) &&
                        (dashboard
                                .dashboardData
                                ?.jadwalUjianHariIniList
                                .isNotEmpty ??
                            false)) ...[
                      const SizedBox(height: 18),
                      _buildJadwalUjianHariIniSection(
                        context,
                        dashboard.dashboardData!.jadwalUjianHariIniList,
                        isDark,
                        user?.isPanitiaImni ?? false,
                      ),
                    ],
                    const SizedBox(height: 22),

                    // 2.5 Menu Tersemat (Hanya tampil saat ada menu yang terpin)
                    if (_pinnedMenuIds.isNotEmpty) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              AppIcon(
                                icon: HugeIcons.strokeRoundedPin,
                                size: 19,
                                color: isDark
                                    ? AppColors.primaryDark
                                    : AppColors.primaryLight,
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'Menu Tersemat',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      (isDark
                                              ? AppColors.primaryDark
                                              : AppColors.primaryLight)
                                          .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${_pinnedMenuIds.length}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? AppColors.primaryDark
                                        : AppColors.primaryLight,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_isCustomizingMenu)
                            TextButton(
                              onPressed: () {
                                HapticHelper.medium();
                                setState(() {
                                  _pinnedMenuIds.clear();
                                });
                                StorageService.savePinnedMenus([]);
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.roseDanger,
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                              ),
                              child: const Text(
                                'Lepas Semua',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      CustomizableMenuGrid(
                        items: _buildPinnedMenuItems(user),
                        sizes: _menuSizes,
                        isEditing: _isCustomizingMenu,
                        pinnedIds: _pinnedMenuIds,
                        onTogglePin: _handleTogglePin,
                        onResize: _handleResizeMenu,
                        onLongPressTile: _toggleCustomizingMenu,
                        onReorder: _handleReorderPinnedMenu,
                      ),
                      const SizedBox(height: 24),
                    ],

                    // 3. Menu Cepat (Ustadz Umum & Wali Ruangan)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            AppIcon(
                              icon: HugeIcons.strokeRoundedLayoutGrid,
                              size: 19,
                              color: isDark
                                  ? AppColors.primaryDark
                                  : AppColors.primaryLight,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Menu Cepat',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        if (_isCustomizingMenu)
                          Row(
                            children: [
                              TextButton.icon(
                                onPressed: _handleResetMenuPreferences,
                                icon: const AppIcon(
                                  icon: HugeIcons.strokeRoundedRotateClockwise,
                                  size: 16,
                                ),
                                label: const Text(
                                  'Reset',
                                  style: TextStyle(fontSize: 12),
                                ),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.roseDanger,
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              FilledButton.icon(
                                onPressed: _toggleCustomizingMenu,
                                icon: const AppIcon(icon: HugeIcons.strokeRoundedTick02, size: 16),
                                label: const Text(
                                  'Selesai',
                                  style: TextStyle(fontSize: 12),
                                ),
                                style: FilledButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  backgroundColor: isDark
                                      ? AppColors.primaryDark
                                      : AppColors.primaryLight,
                                ),
                              ),
                            ],
                          )
                        else
                          InkWell(
                            onTap: _toggleCustomizingMenu,
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? colorScheme.surfaceContainerHigh
                                    : colorScheme.surfaceContainerHighest
                                          .withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppIcon(
                                    icon: HugeIcons.strokeRoundedPreferenceHorizontal,
                                    size: 14,
                                    color: isDark
                                        ? AppColors.primaryDark
                                        : AppColors.primaryLight,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Atur Menu',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? AppColors.primaryDark
                                          : AppColors.primaryLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    CustomizableMenuGrid(
                      items: _buildMenuCepatItems(),
                      sizes: _menuSizes,
                      isEditing: _isCustomizingMenu,
                      pinnedIds: _pinnedMenuIds,
                      onTogglePin: _handleTogglePin,
                      onResize: _handleResizeMenu,
                      onLongPressTile: _toggleCustomizingMenu,
                      onReorder: _handleReorderMenuCepat,
                    ),
                    const SizedBox(height: 18),

                    // Menu Tambahan Khusus Wali Ruangan
                    if (user?.isWaliRuangan ?? false) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              AppIcon(
                                icon: HugeIcons.strokeRoundedUserShield01,
                                size: 19,
                                color: isDark
                                    ? AppColors.primaryDark
                                    : AppColors.primaryLight,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Wali Ruangan (${user?.ruanganWali ?? "-"})',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.primaryContainerDark
                                  : AppColors.primaryContainerLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Akses Khusus',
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
                      const SizedBox(height: 14),
                      CustomizableMenuGrid(
                        items: _buildWaliRuanganItems(user),
                        sizes: _menuSizes,
                        isEditing: _isCustomizingMenu,
                        pinnedIds: _pinnedMenuIds,
                        onTogglePin: _handleTogglePin,
                        onResize: _handleResizeMenu,
                        onLongPressTile: _toggleCustomizingMenu,
                        onReorder: _handleReorderWaliRuangan,
                      ),
                      const SizedBox(height: 18),
                    ],

                    // Menu Tambahan Khusus Kepanitiaan IMNI
                    if (user?.isPanitiaImni ?? false) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const AppIcon(
                                icon: HugeIcons.strokeRoundedSparkles,
                                size: 19,
                                color: AppColors.amberAccent,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Kepanitiaan IMNI (${user?.jabatanPanitiaImni ?? "-"})',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF382305)
                                  : const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Panitia IMNI',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.amberAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      CustomizableMenuGrid(
                        items: _buildPanitiaImniItems(),
                        sizes: _menuSizes,
                        isEditing: _isCustomizingMenu,
                        pinnedIds: _pinnedMenuIds,
                        onTogglePin: _handleTogglePin,
                        onResize: _handleResizeMenu,
                        onLongPressTile: _toggleCustomizingMenu,
                        onReorder: _handleReorderPanitiaImni,
                      ),
                      const SizedBox(height: 18),
                    ],

                    // Menu Kepanitiaan Ikhtibar (Tampil untuk semua Ustadz: Evaluasi Ikhtibar terbuka untuk semua, Kasir/Laporan/SPJ khusus Panitia)
                    if (user != null) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                AppIcon(
                                  icon: HugeIcons.strokeRoundedParty,
                                  size: 19,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    (user.ikhtibarKe != null &&
                                            user.ikhtibarKe!.trim().isNotEmpty)
                                        ? 'Kepanitiaan Ikhtibar ke ${user.ikhtibarKe}'
                                        : 'Kepanitiaan Ikhtibar',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              user.isPanitiaIkhtibar
                                  ? (user.jabatanIkhtibar != null &&
                                            user.jabatanIkhtibar!.isNotEmpty
                                        ? (user.isDivisiIkhtibar &&
                                                  user.namaDivisiIkhtibar !=
                                                      null
                                              ? '${user.jabatanIkhtibar} (${user.namaDivisiIkhtibar})'
                                              : user.jabatanIkhtibar!)
                                        : 'Panitia Ikhtibar')
                                  : 'Dewan Ustadz',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      CustomizableMenuGrid(
                        items: _buildPanitiaIkhtibarItems(user),
                        sizes: _menuSizes,
                        isEditing: _isCustomizingMenu,
                        pinnedIds: _pinnedMenuIds,
                        onTogglePin: _handleTogglePin,
                        onResize: _handleResizeMenu,
                        onLongPressTile: _toggleCustomizingMenu,
                        onReorder: _handleReorderPanitiaIkhtibar,
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<QuickMenuItemData> _sortItemsByOrder(
    List<QuickMenuItemData> items,
    List<String> order,
  ) {
    final itemMap = {for (final item in items) item.id: item};
    final sorted = <QuickMenuItemData>[];
    for (final id in order) {
      if (itemMap.containsKey(id)) {
        sorted.add(itemMap[id]!);
      }
    }
    for (final item in items) {
      if (!sorted.any((e) => e.id == item.id)) {
        sorted.add(item);
      }
    }
    return sorted;
  }

  List<QuickMenuItemData> _getAllMenuCepatItems() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWaliRuangan =
        context.read<AuthProvider>().user?.isWaliRuangan ?? false;
    final primaryColor = isDark
        ? AppColors.primaryDark
        : AppColors.primaryLight;

    return _sortItemsByOrder([
      QuickMenuItemData(
        id: 'kalender',
        icon: HugeIcons.strokeRoundedCalendar03,
        title: 'Kalender',
        shortTitle: 'Kalender',
        subtitle: 'Agenda & Libur',
        accentColor: AppColors.amberAccent,
        onTap: () {
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) => const KalendarScreen(),
          );
        },
      ),
      QuickMenuItemData(
        id: 'jadwal',
        icon: HugeIcons.strokeRoundedClock01,
        title: 'Jadwal Pelajaran',
        shortTitle: 'Jadwal',
        subtitle: 'Sesi Pelajaran',
        accentColor: primaryColor,
        onTap: () {
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) => const JadwalPelajaranScreen(),
          );
        },
      ),
      QuickMenuItemData(
        id: 'mapel',
        icon: HugeIcons.strokeRoundedBook02,
        title: 'Mata Pelajaran',
        shortTitle: 'Mapel',
        subtitle: 'Daftar Kurikulum',
        accentColor: AppColors.skyBlueAccent,
        onTap: () {
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) => const MataPelajaranScreen(),
          );
        },
      ),
      QuickMenuItemData(
        id: 'pelanggaran',
        icon: HugeIcons.strokeRoundedJusticeScale01,
        title: 'Ref. Pelanggaran',
        shortTitle: 'Pelanggaran',
        subtitle: 'Poin Pelanggaran Murid',
        accentColor: AppColors.roseDanger,
        onTap: () {
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) => const ReferensiPelanggaranScreen(),
          );
        },
      ),
      QuickMenuItemData(
        id: 'catatan',
        icon: HugeIcons.strokeRoundedNoteEdit,
        title: 'Catatan Ustadz',
        shortTitle: 'Catatan',
        subtitle: 'Jurnal Harian',
        accentColor: const Color(0xFF8B5CF6),
        onTap: () {
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) => const CatatanUstadzScreen(),
          );
        },
      ),
      QuickMenuItemData(
        id: 'pengumuman',
        icon: HugeIcons.strokeRoundedMegaphone01,
        title: 'Pengumuman',
        shortTitle: 'Info',
        subtitle: 'Informasi Madrasah',
        accentColor: const Color(0xFFF97316),
        onTap: () {
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) => const PengumumanScreen(),
          );
        },
      ),
      QuickMenuItemData(
        id: 'laporan',
        icon: HugeIcons.strokeRoundedAnalyticsUp,
        title: 'Rekap Laporan',
        shortTitle: 'Laporan',
        subtitle: 'Presensi & Nilai',
        accentColor: const Color(0xFF6366F1),
        onTap: () {
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) => const LaporanPengampuScreen(),
          );
        },
      ),
      QuickMenuItemData(
        id: 'tabungan',
        icon: HugeIcons.strokeRoundedWallet01,
        title: 'Buku Tabungan',
        shortTitle: 'Tabungan',
        subtitle: 'Tabungan Madrasah',
        accentColor: const Color(0xFF0D9488),
        onTap: () {
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) => const TabunganScreen(),
          );
        },
      ),
      if (isWaliRuangan)
        QuickMenuItemData(
          id: 'badal',
          icon: HugeIcons.strokeRoundedArrowDataTransferHorizontal,
          title: 'Ustadz Pengganti',
          shortTitle: 'Badal',
          subtitle: 'Tukar Jadwal / Piket',
          accentColor: const Color(0xFFD946EF),
          onTap: () {
            ResponsiveLayout.openSecondaryPage(
              context,
              builder: (_) => const BadalPresensiScreen(),
            );
          },
        ),
      QuickMenuItemData(
        id: 'pengingat_bel',
        icon: HugeIcons.strokeRoundedNotification02,
        title: 'Pengingat Bel',
        shortTitle: 'Alarm Bel',
        subtitle: 'Alarm Jam KBM',
        accentColor: const Color(0xFFEAB308),
        onTap: () {
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) => const PengingatBelScreen(),
          );
        },
      ),
    ], _menuCepatOrder);
  }

  List<QuickMenuItemData> _getAllWaliRuanganItems(dynamic user) {
    return _sortItemsByOrder([
      QuickMenuItemData(
        id: 'wali_kas',
        icon: HugeIcons.strokeRoundedMoney03,
        title: 'Kas Ruangan',
        shortTitle: 'Kas Ruang',
        subtitle: 'Saldo & Mutasi',
        accentColor: const Color(0xFF10B981),
        onTap: () {
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) => const KasRuanganScreen(),
          );
        },
      ),
      QuickMenuItemData(
        id: 'wali_tagihan',
        icon: HugeIcons.strokeRoundedInvoice01,
        title: 'Tagihan',
        shortTitle: 'Tagihan',
        subtitle: 'SPP & Iuran Ruangan',
        accentColor: const Color(0xFFF43F5E),
        onTap: () {
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) =>
                TagihanScreen(initialRuanganId: user?.ruanganWaliId),
          );
        },
      ),
      QuickMenuItemData(
        id: 'wali_murid',
        icon: HugeIcons.strokeRoundedUserMultiple,
        title: 'Anggota Murid',
        shortTitle: 'Murid',
        subtitle: 'Rombongan Belajar',
        accentColor: const Color(0xFF6366F1),
        onTap: () {
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) =>
                DirektoriMuridScreen(ruanganId: user?.ruanganWaliId),
          );
        },
      ),
      QuickMenuItemData(
        id: 'wali_laporan',
        icon: HugeIcons.strokeRoundedUserShield01,
        title: 'Laporan ${user?.ruanganWali ?? "Ruangan"}',
        shortTitle: 'Laporan',
        subtitle: 'Presensi & Nilai',
        accentColor: const Color(0xFF8B5CF6),
        onTap: () {
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) => const LaporanRuanganScreen(),
          );
        },
      ),
    ], _waliRuanganOrder);
  }

  List<QuickMenuItemData> _getAllPanitiaImniItems() {
    return _sortItemsByOrder([
      QuickMenuItemData(
        id: 'imni_tagihan',
        icon: HugeIcons.strokeRoundedMoney02,
        title: 'Tagihan IMNI',
        shortTitle: 'Tagihan',
        subtitle: 'Iuran Peserta IMNI',
        accentColor: AppColors.amberAccent,
        onTap: () {
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) => const PembayaranImniScreen(),
          );
        },
      ),
      QuickMenuItemData(
        id: 'imni_pengeluaran',
        icon: HugeIcons.strokeRoundedShoppingCartCheck01,
        title: 'Pengeluaran',
        shortTitle: 'Belanja',
        subtitle: 'Arus Kas Keluar',
        accentColor: AppColors.roseDanger,
        onTap: () {
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) => const PengeluaranImniScreen(),
          );
        },
      ),
      QuickMenuItemData(
        id: 'imni_presensi',
        icon: HugeIcons.strokeRoundedCheckList,
        title: 'Presensi IMNI',
        shortTitle: 'Presensi',
        subtitle: 'Absensi Acara',
        accentColor: AppColors.skyBlueAccent,
        onTap: () {
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) => const PresensiImniScreen(),
          );
        },
      ),
      QuickMenuItemData(
        id: 'imni_nilai',
        icon: HugeIcons.strokeRoundedStar,
        title: 'Nilai & Leger',
        shortTitle: 'Nilai Leger',
        subtitle: 'Rekapitulasi Nilai',
        accentColor: const Color(0xFF10B981),
        onTap: () {
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) => const NilaiImniScreen(),
          );
        },
      ),
    ], _panitiaImniOrder);
  }

  List<QuickMenuItemData> _getAllPanitiaIkhtibarItems(dynamic user) {
    final isPanitia = user?.isPanitiaIkhtibar == true;
    final isBph = user?.isBphIkhtibar == true;
    final items = <QuickMenuItemData>[
      if (isPanitia && isBph) ...[
        QuickMenuItemData(
          id: 'ikhtibar_kasir',
          icon: HugeIcons.strokeRoundedCashier,
          title: 'Pembayaran Ikhtibar',
          shortTitle: 'Kasir',
          subtitle: 'Bayar Tagihan KK',
          accentColor: AppColors.primaryLight,
          onTap: () {
            ResponsiveLayout.openSecondaryPage(
              context,
              builder: (_) => const KasirIkhtibarScreen(),
            );
          },
        ),
        QuickMenuItemData(
          id: 'ikhtibar_laporan',
          icon: HugeIcons.strokeRoundedAnalytics01,
          title: 'Laporan Pembayaran',
          shortTitle: 'Laporan',
          subtitle: 'Kas Masuk & Dusun',
          accentColor: AppColors.skyBlueAccent,
          onTap: () {
            ResponsiveLayout.openSecondaryPage(
              context,
              builder: (_) => const LaporanIkhtibarScreen(),
            );
          },
        ),
      ],
      if (isPanitia)
        QuickMenuItemData(
          id: 'ikhtibar_spj',
          icon: HugeIcons.strokeRoundedInvoice01,
          title: 'Pengeluaran & SPJ',
          shortTitle: 'Pagu & SPJ',
          subtitle: isBph ? '16 Pos & LPJ Divisi' : 'Pagu & Nota SPJ',
          accentColor: AppColors.roseDanger,
          onTap: () {
            ResponsiveLayout.openSecondaryPage(
              context,
              builder: (_) => const PengeluaranSpjIkhtibarScreen(),
            );
          },
        ),
      QuickMenuItemData(
        id: 'ikhtibar_evaluasi',
        icon: HugeIcons.strokeRoundedComment02,
        title: 'Evaluasi Ikhtibar',
        shortTitle: 'Evaluasi',
        subtitle: 'Pra, Saat & Pasca Acara',
        accentColor: AppColors.amberAccent,
        onTap: () {
          final latestNotif = context
              .read<PanitiaIkhtibarProvider>()
              .latestNotifItems;
          final latestTahap = latestNotif.isNotEmpty
              ? latestNotif.first.tahap
              : null;
          ResponsiveLayout.openSecondaryPage(
            context,
            builder: (_) => EvaluasiIkhtibarScreen(initialTahap: latestTahap),
          );
        },
      ),
    ];

    return _sortItemsByOrder(items, _panitiaIkhtibarOrder);
  }

  List<QuickMenuItemData> _buildPinnedMenuItems(dynamic user) {
    final all = <QuickMenuItemData>[
      ..._getAllMenuCepatItems(),
      if (user?.isWaliRuangan ?? false) ..._getAllWaliRuanganItems(user),
      if (user?.isPanitiaImni ?? false) ..._getAllPanitiaImniItems(),
      if (user != null) ..._getAllPanitiaIkhtibarItems(user),
    ];
    final map = {for (final item in all) item.id: item};
    return _pinnedMenuIds
        .where((id) => map.containsKey(id))
        .map((id) => map[id]!)
        .toList();
  }

  List<QuickMenuItemData> _buildMenuCepatItems() {
    // Saring item yang sedang tersemat di atas agar tidak tampil dobel
    return _getAllMenuCepatItems()
        .where((item) => !_pinnedMenuIds.contains(item.id))
        .toList();
  }

  List<QuickMenuItemData> _buildWaliRuanganItems(dynamic user) {
    // Saring item yang sedang tersemat di atas agar tidak tampil dobel
    return _getAllWaliRuanganItems(
      user,
    ).where((item) => !_pinnedMenuIds.contains(item.id)).toList();
  }

  List<QuickMenuItemData> _buildPanitiaImniItems() {
    // Saring item yang sedang tersemat di atas agar tidak tampil dobel
    return _getAllPanitiaImniItems()
        .where((item) => !_pinnedMenuIds.contains(item.id))
        .toList();
  }

  List<QuickMenuItemData> _buildPanitiaIkhtibarItems(dynamic user) {
    // Saring item yang sedang tersemat di atas agar tidak tampil dobel
    return _getAllPanitiaIkhtibarItems(
      user,
    ).where((item) => !_pinnedMenuIds.contains(item.id)).toList();
  }

  Widget _buildPengumumanCard(
    BuildContext context,
    PengumumanItem p,
    bool isDark,
  ) {
    final isPenting = p.tipe.toLowerCase() == 'penting';
    final isKegiatan = p.tipe.toLowerCase() == 'kegiatan';
    final isLibur = p.tipe.toLowerCase() == 'libur';

    final Color badgeBg;
    final Color badgeText;
    final List<List<dynamic>> badgeIcon;

    if (isPenting) {
      badgeBg = isDark ? const Color(0xFF3B1212) : const Color(0xFFFEE2E2);
      badgeText = AppColors.roseDanger;
      badgeIcon = HugeIcons.strokeRoundedAlertCircle;
    } else if (isKegiatan) {
      badgeBg = isDark ? const Color(0xFF0F2313) : const Color(0xFFD1FAE5);
      badgeText = isDark ? AppColors.primaryDark : const Color(0xFF059669);
      badgeIcon = HugeIcons.strokeRoundedCalendarCheckOut01;
    } else if (isLibur) {
      badgeBg = isDark ? const Color(0xFF382305) : const Color(0xFFFEF3C7);
      badgeText = AppColors.amberAccent;
      badgeIcon = HugeIcons.strokeRoundedBeach;
    } else {
      badgeBg = isDark ? const Color(0xFF0C243B) : const Color(0xFFE0F2FE);
      badgeText = isDark ? AppColors.skyBlueAccent : const Color(0xFF0284C7);
      badgeIcon = HugeIcons.strokeRoundedInformationCircle;
    }

    final hasPdf = p.lampiranPdfUrl != null && p.lampiranPdfUrl!.isNotEmpty;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      onTap: () {
        HapticHelper.light();
        ResponsiveLayout.openFormScreen(
          context,
          maxWidth: 600,
          builder: (_) => DetailPengumumanScreen(pengumuman: p),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppIcon(icon: badgeIcon, size: 12, color: badgeText),
                        const SizedBox(width: 4),
                        Text(
                          p.tipe,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: badgeText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (hasPdf) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF3B1212)
                            : const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.roseDanger.withValues(alpha: 0.3),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIcon(
                            icon: HugeIcons.strokeRoundedPdf01,
                            size: 11,
                            color: AppColors.roseDanger,
                          ),
                          SizedBox(width: 3),
                          Text(
                            'PDF',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              color: AppColors.roseDanger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              Text(
                p.tanggalMulai,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark
                      ? const Color(0xFF8D9387)
                      : const Color(0xFF73796E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            p.judul,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            p.konten,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: isDark ? const Color(0xFFCCCCCC) : const Color(0xFF4B5563),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'Baca Selengkapnya',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.primaryDark
                      : AppColors.primaryLight,
                ),
              ),
              const SizedBox(width: 2),
              AppIcon(
                icon: HugeIcons.strokeRoundedArrowRight01,
                size: 16,
                color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildJadwalUjianHariIniSection(
    BuildContext context,
    List<JadwalUjianHariIniItem> ujianTasks,
    bool isDark,
    bool isPanitiaImni,
  ) {
    final accentColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                AppIcon(icon: HugeIcons.strokeRoundedQuiz01, size: 19, color: accentColor),
                const SizedBox(width: 6),
                const Text(
                  'Jadwal Mengawas Ujian Hari Ini',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${ujianTasks.length} Tugas',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...ujianTasks.map(
          (task) => _buildJadwalUjianHariIniCard(
            context,
            task,
            isDark,
            isPanitiaImni,
          ),
        ),
      ],
    );
  }

  Widget _buildJadwalUjianHariIniCard(
    BuildContext context,
    JadwalUjianHariIniItem task,
    bool isDark,
    bool isPanitiaImni,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final badgeAccent = colorScheme.primary;
    final canOpenAction = !task.isUjianImni || isPanitiaImni;

    final statusBg = task.sudahAbsen
        ? (isDark ? AppColors.hadirBgDark : AppColors.hadirBgLight)
        : (isDark ? AppColors.sakitBgDark : AppColors.sakitBgLight);
    final statusFg = task.sudahAbsen
        ? (isDark ? AppColors.hadirTextDark : AppColors.hadirTextLight)
        : (isDark ? AppColors.sakitTextDark : AppColors.sakitTextLight);

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: canOpenAction
          ? () {
              HapticHelper.light();
              if (task.isUjianImni) {
                context
                    .read<PanitiaImniProvider>()
                    .openPresensiTpqFromDashboard(
                      ruanganId: task.ruanganId,
                      jadwalUjianId: task.id,
                    );
                ResponsiveLayout.openSecondaryPage(
                  context,
                  builder: (_) => const PresensiImniScreen(),
                );
                return;
              }
              if (task.ujianId > 0 && task.ruanganId > 0 && task.id > 0) {
                context.read<PresensiUjianProvider>().openFromDashboard(
                  ujianId: task.ujianId,
                  ruanganId: task.ruanganId,
                  jadwalUjianId: task.id,
                );
              }
              widget.onNavigateToUjian?.call(subTabIndex: 2);
            }
          : null,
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
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: badgeAccent.withValues(alpha: isDark ? 0.2 : 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIcon(
                        icon: HugeIcons.strokeRoundedClock01,
                        size: 12,
                        color: badgeAccent,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${task.jam} • ${task.tipeUjian}',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: badgeAccent,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3.5,
                ),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  task.sudahAbsen ? 'Sudah Presensi' : 'Belum Presensi',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: statusFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            task.namaMapel,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            '${task.namaRuangan} (${task.namaLevel}) • ${task.peranPengawas}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFFD1D5DB) : const Color(0xFF374151),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  task.namaUjian,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? const Color(0xFF8D9387)
                        : const Color(0xFF73796E),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              if (canOpenAction)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      task.isUjianImni
                          ? 'Buka Presensi IMNI TPQ'
                          : 'Isi Presensi Ujian',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: badgeAccent,
                      ),
                    ),
                    const SizedBox(width: 2),
                    AppIcon(
                      icon: HugeIcons.strokeRoundedArrowRight01,
                      size: 15,
                      color: badgeAccent,
                    ),
                  ],
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppIcon(
                      icon: HugeIcons.strokeRoundedInformationCircle,
                      size: 13,
                      color: isDark
                          ? const Color(0xFF8D9387)
                          : const Color(0xFF73796E),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Khusus Panitia IMNI',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? const Color(0xFF8D9387)
                            : const Color(0xFF73796E),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
