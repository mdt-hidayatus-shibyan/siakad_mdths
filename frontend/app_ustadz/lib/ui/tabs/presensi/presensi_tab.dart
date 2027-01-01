import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:mdt_hidayatus_shibyan_mobile/ui/widgets/app_icon.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/utils/date_helper.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/presensi_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/presensi_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/segmented_tab_bar.dart';
import '../../widgets/shimmer_loading.dart';
import '../panitia_imni/presensi_imni_screen.dart';
import 'checkin_ustadz_sheet.dart';
import 'form_presensi_screen.dart';
import 'badal_presensi_screen.dart';

class PresensiTab extends StatefulWidget {
  final VoidCallback? onNavigateToUjian;
  final int initialSubTab;

  const PresensiTab({
    super.key,
    this.onNavigateToUjian,
    this.initialSubTab = 0,
  });

  @override
  State<PresensiTab> createState() => _PresensiTabState();
}

class _PresensiTabState extends State<PresensiTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filterSesiMurid = 'Semua';
  String _filterSesiUstadz = 'Semua';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialSubTab.clamp(0, 1),
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<PresensiProvider>();
      p.fetchSesi();
      p.fetchSesiUstadz();
      p.fetchDaftarBadal();
    });
  }

  @override
  void didUpdateWidget(covariant PresensiTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSubTab != widget.initialSubTab) {
      _tabController.animateTo(widget.initialSubTab.clamp(0, 1));
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _shiftDateMurid(int days) {
    HapticHelper.selection();
    setState(() => _filterSesiMurid = 'Semua');
    final p = context.read<PresensiProvider>();
    p.setSelectedDate(p.selectedDate.add(Duration(days: days)));
  }

  void _shiftDateUstadz(int days) {
    HapticHelper.selection();
    setState(() => _filterSesiUstadz = 'Semua');
    final p = context.read<PresensiProvider>();
    p.setSelectedDateUstadz(p.selectedDateUstadz.add(Duration(days: days)));
  }

  Future<void> _pickDateMurid(BuildContext context) async {
    final provider = context.read<PresensiProvider>();
    final picked = await showDatePicker(
      context: context,
      initialDate: provider.selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 90)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != provider.selectedDate) {
      HapticHelper.light();
      setState(() => _filterSesiMurid = 'Semua');
      provider.setSelectedDate(picked);
    }
  }

  Future<void> _pickDateUstadz(BuildContext context) async {
    final provider = context.read<PresensiProvider>();
    final picked = await showDatePicker(
      context: context,
      initialDate: provider.selectedDateUstadz,
      firstDate: DateTime.now().subtract(const Duration(days: 90)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != provider.selectedDateUstadz) {
      HapticHelper.light();
      setState(() => _filterSesiUstadz = 'Semua');
      provider.setSelectedDateUstadz(picked);
    }
  }

  void _showCheckinModal(BuildContext context, SesiPresensiUstadzItem sesi) {
    CheckinUstadzSheet.show(
      context,
      sesi,
      context.read<PresensiProvider>().selectedDateUstadz,
    );
  }

  Widget _buildUjianFullStateCard({
    required BuildContext context,
    required bool isDark,
    required bool isImni,
    required String? namaUjian,
    required bool isMuridTab,
    required bool isPanitiaImni,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final accentColor = isImni ? AppColors.amberAccent : colorScheme.primary;
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: isImni
                  ? (isDark ? const Color(0xFF382305) : const Color(0xFFFEF3C7))
                  : colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            child: AppIcon(
              icon: isImni
                  ? HugeIcons.strokeRoundedGraduationCap
                  : HugeIcons.strokeRoundedTaskDone01,
              size: 40,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            isImni ? 'Kelas Ini Masa Ujian IMNI' : 'Masa Ujian Madrasah',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isImni
                  ? (isDark ? Colors.white : const Color(0xFF92400E))
                  : (isDark ? Colors.white : colorScheme.onPrimaryContainer),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: isImni
                  ? (isDark ? const Color(0xFF241505) : const Color(0xFFFDE68A))
                  : colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              namaUjian ??
                  (isImni
                      ? 'Ujian IMNI Sedang Berlangsung'
                      : 'Ujian Madrasah Sedang Berlangsung'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isImni
                    ? (isDark
                          ? AppColors.amberAccent
                          : const Color(0xFF78350F))
                    : colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isImni
                ? (isMuridTab
                      ? 'Kelas akhir ini bertepatan dengan masa Ujian IMNI, sehingga presensi KBM reguler tidak diberlakukan. Kelas selain IMNI tetap tampil seperti biasa.'
                      : 'Kelas akhir ini bertepatan dengan masa Ujian IMNI, sehingga presensi mengajar reguler tidak diberlakukan. Kelas selain IMNI tetap tampil seperti biasa.')
                : (isMuridTab
                      ? 'Presensi KBM reguler dinonaktifkan pada tanggal pelaksanaan ujian. Silakan gunakan modul Presensi Ujian untuk mencatat kehadiran murid.'
                      : 'Presensi mengajar reguler ditiadakan pada tanggal pelaksanaan ujian. Silakan gunakan modul Presensi Pengawas Ujian untuk mencatat kehadiran dan berita acara.'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? const Color(0xFF8D9387) : const Color(0xFF73796E),
            ),
          ),
          if (isImni && isPanitiaImni) ...[
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () {
                HapticHelper.medium();
                ResponsiveLayout.openSecondaryPage(
                  context,
                  builder: (_) => const PresensiImniScreen(),
                );
              },
              icon: const AppIcon(icon: HugeIcons.strokeRoundedArrowRight02, size: 16),
              label: const Text('Buka Presensi IMNI'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.amberAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ] else if (isImni) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.red.withValues(alpha: 0.28)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppIcon(
                    icon: HugeIcons.strokeRoundedSquareLock02,
                    size: 16,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Anda bukan panitia — Guru yang bukan panitia IMNI tidak dapat melakukan presensi murid/ustadz pada masa ujian IMNI.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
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
  }

  Widget _buildSessionUjianNotice({
    required BuildContext context,
    required bool isDark,
    required bool isImni,
    required String? namaUjian,
    required bool isPanitiaImni,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final accentColor = isImni ? AppColors.amberAccent : colorScheme.primary;
    final label = isImni
        ? 'Kelas ini masa ujian IMNI${namaUjian != null && namaUjian.isNotEmpty ? ' ($namaUjian)' : ''}'
        : 'Kelas ini masa ujian${namaUjian != null && namaUjian.isNotEmpty ? ' ($namaUjian)' : ''}';
    final canRedirect = !isImni || isPanitiaImni;
    return InkWell(
      onTap: canRedirect
          ? () {
              HapticHelper.light();
              if (isImni) {
                ResponsiveLayout.openSecondaryPage(
                  context,
                  builder: (_) => const PresensiImniScreen(),
                );
              } else {
                widget.onNavigateToUjian?.call();
              }
            }
          : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: accentColor.withValues(alpha: 0.28)),
        ),
        child: Row(
          children: [
            AppIcon(
              icon: isImni ? HugeIcons.strokeRoundedGraduationCap : HugeIcons.strokeRoundedTaskDone01,
              size: 14,
              color: accentColor,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: isImni
                      ? (isDark ? AppColors.amberAccent : const Color(0xFFB45309))
                      : colorScheme.onPrimaryContainer,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (canRedirect) ...[
              const SizedBox(width: 6),
              Text(
                isImni ? 'Presensi IMNI →' : 'Presensi Ujian →',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
              ),
            ] else ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppIcon(
                      icon: HugeIcons.strokeRoundedSquareLock02,
                      size: 11,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Anda bukan panitia',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? const Color(0xFFFCA5A5)
                            : const Color(0xFFB91C1C),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMiniStat(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: 0.25),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            '$label $count',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaliOnlyStateCard({
    required BuildContext context,
    required bool isDark,
    required bool isMuridTab,
    String? customMessage,
  }) {
    final description = (customMessage != null && customMessage.trim().isNotEmpty)
        ? customMessage.trim()
        : (isMuridTab
              ? 'Ustadz yang bukan Wali Ruangan tidak dapat menginput presensi murid pada hari efektif (KBM reguler maupun kegiatan khusus).'
              : 'Ustadz yang bukan Wali Ruangan tidak dapat menginput presensi ustadz pada hari efektif (KBM reguler maupun kegiatan khusus).');

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF382305)
                  : const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppColors.amberAccent.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            child: const AppIcon(
              icon: HugeIcons.strokeRoundedUserLock01,
              size: 40,
              color: AppColors.amberAccent,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Khusus Wali Ruangan',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF92400E),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF241505)
                  : const Color(0xFFFDE68A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              isMuridTab
                  ? 'Input Presensi Murid Terbatas'
                  : 'Input Presensi Ustadz Terbatas',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isDark
                    ? AppColors.amberAccent
                    : const Color(0xFF78350F),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: isDark
                  ? const Color(0xFFCBD5E1)
                  : const Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.red.withValues(alpha: 0.25)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppIcon(
                  icon: HugeIcons.strokeRoundedInformationCircle,
                  size: 16,
                  color: Colors.redAccent,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Pencatatan presensi hari efektif dilakukan oleh Wali Ruangan atau Sekretaris Ruangan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final presensi = context.watch<PresensiProvider>();
    final authUser = context.watch<AuthProvider>().user;
    final isPanitiaImni = authUser?.isPanitiaImni ?? false;
    final isWaliRuangan = authUser?.isWaliRuangan ?? false;
    final isRestrictedMurid = !isWaliRuangan || !presensi.canInputPresensiMurid;
    final isRestrictedUstadz = !presensi.canInputPresensiUstadz;

    return Scaffold(
      appBar: CustomAppBar(titleText: 'Presensi'),
      body: Column(
        children: [
          // Segmented Navigation Pill (Consistent with Bottom Navigation)
          SegmentedTabBar(
            selectedIndex: _tabController.index,
            onTabChanged: (idx) {
              _tabController.animateTo(idx);
              setState(() {});
            },
            items: [
              SegmentedTabItem(
                activeIcon: HugeIcons.strokeRoundedUserMultiple,
                inactiveIcon: HugeIcons.strokeRoundedUserMultiple,
                label: 'Presensi Murid',
                activeColor: isDark
                    ? AppColors.primaryDark
                    : AppColors.primaryLight,
              ),
              SegmentedTabItem(
                activeIcon: HugeIcons.strokeRoundedIdentityCard,
                inactiveIcon: HugeIcons.strokeRoundedIdentityCard,
                label: 'Presensi Ustadz',
                activeColor: isDark
                    ? AppColors.primaryDark
                    : AppColors.primaryLight,
              ),
            ],
          ),

          // Tab Views
          Expanded(
            child: ResponsiveCenter(
              maxWidth: 1080,
              child: TabBarView(
                controller: _tabController,
                children: [
                // ===================================================================
                // SUB-TAB 1: PRESENSI MURID (KBM)
                // ===================================================================
                RefreshIndicator(
                  onRefresh: () => presensi.fetchSesi(),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      16,
                      16,
                      ResponsiveLayout.shellBottomPadding(context),
                    ),
                    children: [
                      // 1. DATE PICKER SELECTOR BAR
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? colorScheme.surfaceContainerHigh
                              : colorScheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const AppIcon(icon: HugeIcons.strokeRoundedArrowLeft01),
                              onPressed: () => _shiftDateMurid(-1),
                            ),
                            GestureDetector(
                              onTap: () => _pickDateMurid(context),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppIcon(
                                    icon: HugeIcons.strokeRoundedCalendar01,
                                    size: 15,
                                    color: isDark
                                        ? AppColors.primaryDark
                                        : AppColors.primaryLight,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    DateHelper.formatTanggalIndo(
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
                              icon: const AppIcon(icon: HugeIcons.strokeRoundedArrowRight01),
                              onPressed: () => _shiftDateMurid(1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // BANNER GURU PENGGANTI (BADAL) - Hanya tampil jika KBM Reguler & Wali Ruangan
                      if (!presensi.isEvent && !isRestrictedMurid) ...[
                        M3ScaleOnPress(
                          onTap: () {
                            HapticHelper.medium();
                            ResponsiveLayout.openSecondaryPage(
                              context,
                              builder: (_) => const BadalPresensiScreen(),
                            );
                          },
                          pressedScale: 0.96,
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? colorScheme.surfaceContainerHigh
                                  : colorScheme.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.primaryDark.withValues(
                                            alpha: 0.25,
                                          )
                                        : AppColors.primaryLight.withValues(
                                            alpha: 0.2,
                                          ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: AppIcon(
                                    icon: HugeIcons.strokeRoundedArrowDataTransferHorizontal,
                                    size: 20,
                                    color: isDark
                                        ? AppColors.primaryDark
                                        : AppColors.primaryLight,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Guru Pengganti (Badal)',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: isDark
                                              ? AppColors.onPrimaryContainerDark
                                              : AppColors
                                                    .onPrimaryContainerLight,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Gantikan ustadz lain & isi presensi di kelas manapun',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isDark
                                              ? AppColors.primaryDark
                                              : AppColors.primaryLight,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                AppIcon(
                                  icon: HugeIcons.strokeRoundedArrowRight01,
                                  size: 20,
                                  color: isDark
                                      ? AppColors.primaryDark
                                      : AppColors.primaryLight,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ] else if (presensi.isEvent) ...[
                        // BANNER KEGIATAN / ACARA KHUSUS (HARI EFEKTIF NON-KBM / HAFLAH / LOMBA)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.primaryContainerDark.withValues(
                                    alpha: 0.3,
                                  )
                                : AppColors.primaryContainerLight.withValues(
                                    alpha: 0.6,
                                  ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.primaryDark.withValues(alpha: 0.4)
                                  : AppColors.primaryLight.withValues(
                                      alpha: 0.35,
                                    ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.primaryDark.withValues(
                                          alpha: 0.25,
                                        )
                                      : AppColors.primaryLight.withValues(
                                          alpha: 0.2,
                                        ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: AppIcon(
                                  icon: HugeIcons.strokeRoundedParty,
                                  size: 22,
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
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            presensi.eventInfo?.namaKegiatan ??
                                                'Agenda Madrasah',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: isDark
                                                  ? AppColors
                                                        .onPrimaryContainerDark
                                                  : AppColors
                                                        .onPrimaryContainerLight,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? AppColors.primaryDark
                                                : AppColors.primaryLight,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            presensi.eventInfo?.tipePresensi ==
                                                    'multi_sesi'
                                                ? 'Multi Sesi'
                                                : 'Presensi Harian',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Masa kegiatan madrasah • Presensi kehadiran murid',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark
                                            ? AppColors.primaryDark
                                            : AppColors.primaryLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // FILTER CHIP JIKA MULTI SESI
                        if (!isRestrictedMurid &&
                            presensi.eventInfo != null &&
                            presensi.eventInfo!.tipePresensi == 'multi_sesi' &&
                            presensi.eventInfo!.sesiList.length > 1) ...[
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: const Text('Semua Sesi'),
                                    selected: _filterSesiMurid == 'Semua',
                                    onSelected: (val) {
                                      if (val) {
                                        setState(
                                          () => _filterSesiMurid = 'Semua',
                                        );
                                      }
                                    },
                                    selectedColor: isDark
                                        ? AppColors.primaryContainerDark
                                        : AppColors.primaryContainerLight,
                                    side: BorderSide.none,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                                ...presensi.eventInfo!.sesiList.map((s) {
                                  final isSel = _filterSesiMurid == s;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text('Sesi $s'),
                                      selected: isSel,
                                      onSelected: (val) {
                                        if (val) {
                                          setState(() => _filterSesiMurid = s);
                                        }
                                      },
                                      selectedColor: isDark
                                          ? AppColors.primaryContainerDark
                                          : AppColors.primaryContainerLight,
                                      side: BorderSide.none,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],

                      // 1. Kondisi Khusus: MASA UJIAN MADRASAH / IMNI
                      if (presensi.isUjian) ...[
                        _buildUjianFullStateCard(
                          context: context,
                          isDark: isDark,
                          isImni: presensi.isUjianImni,
                          namaUjian: presensi.namaUjian,
                          isMuridTab: true,
                          isPanitiaImni: isPanitiaImni,
                        ),
                      ] else if (presensi.isLibur) ...[
                        GlassCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 32,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 76,
                                height: 76,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF382305)
                                      : const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: AppColors.amberAccent.withValues(
                                      alpha: 0.5,
                                    ),
                                    width: 1.5,
                                  ),
                                ),
                                child: const AppIcon(
                                  icon: HugeIcons.strokeRoundedBeach,
                                  size: 40,
                                  color: AppColors.amberAccent,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Text(
                                'Hari Libur Madrasah',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF92400E),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF241505)
                                      : const Color(0xFFFDE68A),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  presensi.keteranganLibur ??
                                      'Kegiatan Belajar Mengajar (KBM) Diliburkan',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? AppColors.amberAccent
                                        : const Color(0xFF78350F),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Presensi kehadiran murid tidak dibuka pada hari libur madrasah.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark
                                      ? const Color(0xFF8D9387)
                                      : const Color(0xFF73796E),
                                ),
                              ),
                              const SizedBox(height: 20),
                              OutlinedButton.icon(
                                onPressed: () => _pickDateMurid(context),
                                icon: const AppIcon(
                                  icon: HugeIcons.strokeRoundedCalendarSetting01,
                                  size: 16,
                                ),
                                label: const Text('Pilih Tanggal Lain'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else if (isRestrictedMurid) ...[
                        _buildWaliOnlyStateCard(
                          context: context,
                          isDark: isDark,
                          isMuridTab: true,
                          customMessage: presensi.restrictedMessageMurid,
                        ),
                      ] else ...[
                        // 2. Kondisi Hari Aktif KBM / Acara Khusus: Tampilkan Daftar Sesi
                        Builder(
                          builder: (context) {
                            final displayedMuridSesiList = presensi.sesiList
                                .where((s) {
                                  if (!presensi.isEvent) return true;
                                  if (_filterSesiMurid == 'Semua') return true;
                                  return (s.sesi ?? '').toLowerCase() ==
                                      _filterSesiMurid.toLowerCase();
                                })
                                .toList();

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  presensi.isEvent
                                      ? 'Daftar Presensi Murid (${displayedMuridSesiList.length} Sesi/Ruangan)'
                                      : 'Daftar Sesi Mengajar Murid',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                if (presensi.isLoading)
                                  const ShimmerLoadingList(count: 3)
                                else if (displayedMuridSesiList.isEmpty)
                                  GlassCard(
                                    padding: const EdgeInsets.all(24),
                                    child: Center(
                                      child: Text(
                                        presensi.isEvent
                                            ? 'Tidak ada agenda presensi untuk filter sesi ini.'
                                            : 'Tidak ada jadwal mengajar pada tanggal ini.',
                                      ),
                                    ),
                                  )
                                else
                                  ...displayedMuridSesiList.map(
                                    (sesi) => GlassCard(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: isDark
                                                      ? AppColors
                                                            .primaryContainerDark
                                                            .withValues(
                                                              alpha: 0.3,
                                                            )
                                                      : AppColors
                                                            .primaryContainerLight
                                                            .withValues(
                                                              alpha: 0.6,
                                                            ),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: isDark
                                                        ? AppColors.primaryDark
                                                              .withValues(
                                                                alpha: 0.3,
                                                              )
                                                        : AppColors.primaryLight
                                                              .withValues(
                                                                alpha: 0.25,
                                                              ),
                                                  ),
                                                ),
                                                child: Text(
                                                  sesi.isEvent
                                                      ? 'Sesi ${sesi.sesi ?? sesi.jam}'
                                                      : sesi.jam,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                    color: isDark
                                                        ? AppColors.primaryDark
                                                        : AppColors
                                                              .primaryLight,
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: sesi.isUjian
                                                      ? (sesi.isUjianImni
                                                            ? AppColors
                                                                  .amberAccent
                                                            : Theme.of(
                                                                context,
                                                              ).colorScheme.primary)
                                                          .withValues(
                                                            alpha: 0.15,
                                                          )
                                                      : (sesi.isBebasKbm
                                                            ? AppColors
                                                                  .amberAccent
                                                                  .withValues(
                                                                    alpha: 0.15,
                                                                  )
                                                            : (sesi.sudahAbsen
                                                                  ? (isDark
                                                                        ? AppColors
                                                                              .hadirBgDark
                                                                        : AppColors
                                                                              .hadirBgLight)
                                                                  : (isDark
                                                                        ? const Color(
                                                                            0xFF451A03,
                                                                          )
                                                                        : const Color(
                                                                            0xFFFEF3C7,
                                                                          )))),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: sesi.isUjian
                                                        ? (sesi.isUjianImni
                                                              ? AppColors
                                                                    .amberAccent
                                                              : Theme.of(
                                                                  context,
                                                                ).colorScheme.primary)
                                                            .withValues(
                                                              alpha: 0.4,
                                                            )
                                                        : (sesi.isBebasKbm
                                                              ? AppColors
                                                                    .amberAccent
                                                                    .withValues(
                                                                      alpha:
                                                                          0.4,
                                                                    )
                                                              : (sesi.sudahAbsen
                                                                    ? (isDark
                                                                          ? AppColors
                                                                                .hadirTextDark
                                                                          : const Color(
                                                                              0xFF86EFAC,
                                                                            ))
                                                                    : (isDark
                                                                          ? AppColors
                                                                                .sakitTextDark
                                                                          : const Color(
                                                                              0xFFFDE68A,
                                                                            )))
                                                                  .withValues(
                                                                    alpha: 0.5,
                                                                  )),
                                                    width: 0.8,
                                                  ),
                                                ),
                                                child: Text(
                                                  sesi.isUjian
                                                      ? (sesi.isUjianImni
                                                            ? '🎓 Ujian IMNI'
                                                            : '📝 Masa Ujian')
                                                      : (sesi.isBebasKbm
                                                            ? '⏸ Bebas KBM'
                                                            : (sesi.sudahAbsen
                                                                  ? (sesi.isEvent
                                                                        ? '✓ Selesai (${sesi.hadirCount}/${sesi.totalMurid})'
                                                                        : '✓ Selesai')
                                                                  : '● Belum Presensi')),
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                    color: sesi.isUjian
                                                        ? (sesi.isUjianImni
                                                              ? AppColors
                                                                    .amberAccent
                                                              : Theme.of(
                                                                  context,
                                                                ).colorScheme.primary)
                                                        : (sesi.isBebasKbm
                                                              ? AppColors
                                                                    .amberAccent
                                                              : (sesi.sudahAbsen
                                                                    ? (isDark
                                                                          ? AppColors
                                                                                .hadirTextDark
                                                                          : AppColors
                                                                                .hadirTextLight)
                                                                    : (isDark
                                                                          ? AppColors
                                                                                .sakitTextDark
                                                                          : AppColors
                                                                                .sakitTextLight))),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            sesi.isEvent
                                                ? (sesi.namaKegiatan ??
                                                      sesi.pelajaran)
                                                : sesi.pelajaran,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            sesi.isEvent
                                                ? 'Ruangan: ${sesi.kelas} • Total: ${sesi.totalMurid} Murid'
                                                : 'Ruangan: ${sesi.kelas} • Guru: ${sesi.guru}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: isDark
                                                  ? const Color(0xFF8D9387)
                                                  : const Color(0xFF73796E),
                                            ),
                                          ),
                                          if (sesi.isEvent &&
                                              sesi.sudahAbsen) ...[
                                            const SizedBox(height: 10),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 6,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: isDark
                                                    ? AppColors
                                                          .surfaceContainerLowDark
                                                    : const Color(0xFFF8FAFC),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: isDark
                                                      ? AppColors.outlineDark
                                                      : const Color(0xFFE2E8F0),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceAround,
                                                children: [
                                                  _buildMiniStat(
                                                    'Hadir',
                                                    sesi.hadirCount,
                                                    AppColors.hadirTextLight,
                                                  ),
                                                  _buildMiniStat(
                                                    'Sakit',
                                                    sesi.sakitCount,
                                                    AppColors.sakitTextLight,
                                                  ),
                                                  _buildMiniStat(
                                                    'Izin',
                                                    sesi.izinCount,
                                                    AppColors.izinTextLight,
                                                  ),
                                                  _buildMiniStat(
                                                    'Alpha',
                                                    sesi.alphaCount,
                                                    AppColors.alphaTextLight,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                          if (sesi.isBebasKbm) ...[
                                            const SizedBox(height: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 6,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppColors.amberAccent
                                                    .withValues(alpha: 0.12),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: AppColors.amberAccent
                                                      .withValues(alpha: 0.25),
                                                ),
                                              ),
                                              child: Row(
                                                children: [
                                                  const AppIcon(
                                                    icon: HugeIcons.strokeRoundedInformationCircle,
                                                    size: 14,
                                                    color:
                                                        AppColors.amberAccent,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Expanded(
                                                    child: Text(
                                                      sesi.keteranganBebasKbm !=
                                                                  null &&
                                                              sesi
                                                                  .keteranganBebasKbm!
                                                                  .isNotEmpty
                                                          ? 'Sesi Bebas KBM: ${sesi.keteranganBebasKbm}'
                                                          : 'Sesi Bebas KBM (Presensi tidak diberlakukan)',
                                                      style: TextStyle(
                                                        fontSize: 10.5,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: isDark
                                                            ? AppColors
                                                                  .amberAccent
                                                            : const Color(
                                                                0xFFB45309,
                                                              ),
                                                      ),
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                          if (sesi.isUjian) ...[
                                            const SizedBox(height: 8),
                                            _buildSessionUjianNotice(
                                              context: context,
                                              isDark: isDark,
                                              isImni: sesi.isUjianImni,
                                              namaUjian: sesi.namaUjian,
                                              isPanitiaImni: isPanitiaImni,
                                            ),
                                          ],
                                          if (sesi.isMilikWali &&
                                              !sesi.isEvent) ...[
                                            const SizedBox(height: 6),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: isDark
                                                    ? AppColors
                                                          .primaryContainerDark
                                                          .withValues(
                                                            alpha: 0.3,
                                                          )
                                                    : AppColors
                                                          .primaryContainerLight
                                                          .withValues(
                                                            alpha: 0.6,
                                                          ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: isDark
                                                      ? AppColors.primaryDark
                                                            .withValues(
                                                              alpha: 0.3,
                                                            )
                                                      : AppColors.primaryLight
                                                            .withValues(
                                                              alpha: 0.25,
                                                            ),
                                                ),
                                              ),
                                              child: Text(
                                                'Ruangan Binaan (Akses Wali Ruangan)',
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
                                          if (!sesi.isBebasKbm &&
                                              !sesi.isUjian) ...[
                                            const SizedBox(height: 14),
                                            SizedBox(
                                              width: double.infinity,
                                              height: 40,
                                              child: ElevatedButton.icon(
                                                onPressed: () {
                                                  HapticHelper.light();
                                                  if (sesi.isEvent) {
                                                    ResponsiveLayout.openFormScreen(
                                                      context,
                                                      maxWidth: 620,
                                                      builder: (_) =>
                                                          FormPresensiScreen(
                                                            isEvent: true,
                                                            kalendarId: sesi
                                                                .kalendarPendidikanId,
                                                            ruanganId:
                                                                sesi.ruanganId,
                                                            sesi: sesi.sesi,
                                                            mapel:
                                                                sesi.namaKegiatan ??
                                                                sesi.pelajaran,
                                                            ruangan: sesi.kelas,
                                                            jam:
                                                                'Sesi ${sesi.sesi ?? ""}',
                                                            tanggal: presensi
                                                                .selectedDate,
                                                            sudahAbsen:
                                                                sesi.sudahAbsen,
                                                          ),
                                                    );
                                                  } else {
                                                    ResponsiveLayout.openFormScreen(
                                                      context,
                                                      maxWidth: 620,
                                                      builder: (_) =>
                                                          FormPresensiScreen(
                                                            jadwalId: sesi.id,
                                                            mapel:
                                                                sesi.pelajaran,
                                                            ruangan: sesi.kelas,
                                                            jam: sesi.jam,
                                                            tanggal: presensi
                                                                .selectedDate,
                                                            sudahAbsen:
                                                                sesi.sudahAbsen,
                                                          ),
                                                    );
                                                  }
                                                },
                                                icon: AppIcon(
                                                  icon: sesi.sudahAbsen
                                                      ? HugeIcons.strokeRoundedNoteEdit
                                                      : HugeIcons.strokeRoundedUserCheck01,
                                                  size: 18,
                                                ),
                                                label: Text(
                                                  sesi.isEvent
                                                      ? (sesi.sudahAbsen
                                                            ? 'Edit Presensi Sesi ${sesi.sesi ?? ""}'
                                                            : 'Buka Presensi Sesi ${sesi.sesi ?? ""}')
                                                      : (sesi.sudahAbsen
                                                            ? 'Edit Presensi'
                                                            : 'Buka Presensi'),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),

                // ===================================================================
                // SUB-TAB 2: PRESENSI USTADZ (CHECK-IN PER JADWAL) & BADAL
                // ===================================================================
                RefreshIndicator(
                  onRefresh: () => presensi.fetchSesiUstadz(),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      16,
                      16,
                      ResponsiveLayout.shellBottomPadding(context),
                    ),
                    children: [
                      // 1. DATE PICKER SELECTOR BAR
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? colorScheme.surfaceContainerHigh
                              : colorScheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const AppIcon(icon: HugeIcons.strokeRoundedArrowLeft01),
                              onPressed: () => _shiftDateUstadz(-1),
                            ),
                            GestureDetector(
                              onTap: () => _pickDateUstadz(context),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppIcon(
                                    icon: HugeIcons.strokeRoundedCalendar01,
                                    size: 15,
                                    color: isDark
                                        ? AppColors.primaryDark
                                        : AppColors.primaryLight,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    DateHelper.formatTanggalIndo(
                                      presensi.selectedDateUstadz,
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
                              icon: const AppIcon(icon: HugeIcons.strokeRoundedArrowRight01),
                              onPressed: () => _shiftDateUstadz(1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // BANNER GURU PENGGANTI (BADAL) - Hanya jika KBM Reguler & Wali Ruangan
                      if (!presensi.isEventUstadz && isWaliRuangan) ...[
                        M3ScaleOnPress(
                          onTap: () {
                            HapticHelper.medium();
                            ResponsiveLayout.openSecondaryPage(
                              context,
                              builder: (_) => const BadalPresensiScreen(),
                            );
                          },
                          pressedScale: 0.96,
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? colorScheme.surfaceContainerHigh
                                  : colorScheme.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.primaryDark.withValues(
                                            alpha: 0.25,
                                          )
                                        : AppColors.primaryLight.withValues(
                                            alpha: 0.2,
                                          ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: AppIcon(
                                    icon: HugeIcons.strokeRoundedArrowDataTransferHorizontal,
                                    size: 20,
                                    color: isDark
                                        ? AppColors.primaryDark
                                        : AppColors.primaryLight,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Guru Pengganti (Badal)',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: isDark
                                              ? AppColors.onPrimaryContainerDark
                                              : AppColors
                                                    .onPrimaryContainerLight,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Gantikan ustadz lain & isi presensi di kelas manapun',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isDark
                                              ? AppColors.primaryDark
                                              : AppColors.primaryLight,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                AppIcon(
                                  icon: HugeIcons.strokeRoundedArrowRight01,
                                  size: 20,
                                  color: isDark
                                      ? AppColors.primaryDark
                                      : AppColors.primaryLight,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ] else if (presensi.isEventUstadz) ...[
                        // BANNER KEGIATAN / ACARA KHUSUS (USTADZ)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.primaryContainerDark.withValues(
                                    alpha: 0.3,
                                  )
                                : AppColors.primaryContainerLight.withValues(
                                    alpha: 0.6,
                                  ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.primaryDark.withValues(alpha: 0.4)
                                  : AppColors.primaryLight.withValues(
                                      alpha: 0.35,
                                    ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.primaryDark.withValues(
                                          alpha: 0.25,
                                        )
                                      : AppColors.primaryLight.withValues(
                                          alpha: 0.2,
                                        ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: AppIcon(
                                  icon: HugeIcons.strokeRoundedIdentityCard,
                                  size: 22,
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
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            presensi
                                                    .eventInfoUstadz
                                                    ?.namaKegiatan ??
                                                'Agenda Kegiatan Ustadz',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: isDark
                                                  ? AppColors
                                                        .onPrimaryContainerDark
                                                  : AppColors
                                                        .onPrimaryContainerLight,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? AppColors.primaryDark
                                                : AppColors.primaryLight,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            presensi
                                                        .eventInfoUstadz
                                                        ?.tipePresensi ==
                                                    'multi_sesi'
                                                ? 'Multi Sesi'
                                                : 'Presensi Harian',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Check-in kehadiran ustadz untuk agenda kegiatan madrasah',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark
                                            ? AppColors.primaryDark
                                            : AppColors.primaryLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // FILTER CHIP JIKA MULTI SESI
                        if (!isRestrictedUstadz &&
                            presensi.eventInfoUstadz != null &&
                            presensi.eventInfoUstadz!.tipePresensi ==
                                'multi_sesi' &&
                            presensi.eventInfoUstadz!.sesiList.length > 1) ...[
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: const Text('Semua Sesi'),
                                    selected: _filterSesiUstadz == 'Semua',
                                    onSelected: (val) {
                                      if (val) {
                                        setState(
                                          () => _filterSesiUstadz = 'Semua',
                                        );
                                      }
                                    },
                                    selectedColor: isDark
                                        ? AppColors.primaryContainerDark
                                        : AppColors.primaryContainerLight,
                                    side: BorderSide.none,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                                ...presensi.eventInfoUstadz!.sesiList.map((s) {
                                  final isSel = _filterSesiUstadz == s;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text('Sesi $s'),
                                      selected: isSel,
                                      onSelected: (val) {
                                        if (val) {
                                          setState(() => _filterSesiUstadz = s);
                                        }
                                      },
                                      selectedColor: isDark
                                          ? AppColors.primaryContainerDark
                                          : AppColors.primaryContainerLight,
                                      side: BorderSide.none,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],

                      // 1. Kondisi Khusus: MASA UJIAN MADRASAH / IMNI
                      if (presensi.isUjianUstadz) ...[
                        _buildUjianFullStateCard(
                          context: context,
                          isDark: isDark,
                          isImni: presensi.isUjianImniUstadz,
                          namaUjian: presensi.namaUjianUstadz,
                          isMuridTab: false,
                          isPanitiaImni: isPanitiaImni,
                        ),
                      ] else if (presensi.isLiburUstadz) ...[
                        GlassCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 32,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 76,
                                height: 76,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF382305)
                                      : const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: AppColors.amberAccent.withValues(
                                      alpha: 0.5,
                                    ),
                                    width: 1.5,
                                  ),
                                ),
                                child: const AppIcon(
                                  icon: HugeIcons.strokeRoundedBeach,
                                  size: 40,
                                  color: AppColors.amberAccent,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Text(
                                'Hari Libur Madrasah',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF92400E),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF241505)
                                      : const Color(0xFFFDE68A),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  presensi.keteranganLiburUstadz ??
                                      'Kegiatan Belajar Mengajar Diliburkan',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? AppColors.amberAccent
                                        : const Color(0xFF78350F),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Check-in presensi mengajar ustadz tidak dibuka pada hari libur madrasah.',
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
                        const SizedBox(height: 16),
                      ] else if (isRestrictedUstadz) ...[
                        _buildWaliOnlyStateCard(
                          context: context,
                          isDark: isDark,
                          isMuridTab: false,
                          customMessage: presensi.restrictedMessageUstadz,
                        ),
                        const SizedBox(height: 16),
                      ] else ...[
                        // 2. Sesi Mengajar Ustadz & Tombol Check-In Mandiri / Acara
                        Builder(
                          builder: (context) {
                            final displayedUstadzSesiList = presensi
                                .sesiUstadzList
                                .where((s) {
                                  if (!presensi.isEventUstadz) return true;
                                  if (_filterSesiUstadz == 'Semua') return true;
                                  return (s.sesi ?? '').toLowerCase() ==
                                      _filterSesiUstadz.toLowerCase();
                                })
                                .toList();

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      presensi.isEventUstadz
                                          ? 'Presensi Kehadiran Ustadz'
                                          : 'Jadwal Mengajar & Check-In',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '${displayedUstadzSesiList.length} ${presensi.isEventUstadz ? 'Sesi' : 'Jadwal'}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? AppColors.primaryDark
                                            : AppColors.primaryLight,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                if (presensi.isLoadingUstadz)
                                  const ShimmerLoadingList(count: 2)
                                else if (displayedUstadzSesiList.isEmpty)
                                  GlassCard(
                                    padding: const EdgeInsets.all(20),
                                    child: Center(
                                      child: Text(
                                        presensi.isEventUstadz
                                            ? 'Tidak ada agenda sesi pada filter ini.'
                                            : 'Anda tidak memiliki jadwal mengajar pada tanggal ini.',
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  )
                                else
                                  ...displayedUstadzSesiList.map(
                                    (sesi) => GlassCard(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: isDark
                                                      ? AppColors
                                                            .primaryContainerDark
                                                            .withValues(
                                                              alpha: 0.3,
                                                            )
                                                      : AppColors
                                                            .primaryContainerLight
                                                            .withValues(
                                                              alpha: 0.6,
                                                            ),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: isDark
                                                        ? AppColors.primaryDark
                                                              .withValues(
                                                                alpha: 0.3,
                                                              )
                                                        : AppColors.primaryLight
                                                              .withValues(
                                                                alpha: 0.25,
                                                              ),
                                                  ),
                                                ),
                                                child: Text(
                                                  sesi.isEvent
                                                      ? 'Sesi ${sesi.sesi ?? ""}'
                                                      : sesi.jam,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                    color: isDark
                                                        ? AppColors.primaryDark
                                                        : AppColors
                                                              .primaryLight,
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      sesi.isUjian &&
                                                          !sesi.sudahCheckin
                                                      ? (sesi.isUjianImni
                                                                ? AppColors
                                                                      .amberAccent
                                                                : Theme.of(
                                                                    context,
                                                                  ).colorScheme.primary)
                                                            .withValues(
                                                              alpha: 0.15,
                                                            )
                                                      : (sesi.isBebasKbm &&
                                                                !sesi
                                                                    .sudahCheckin
                                                            ? AppColors
                                                                  .amberAccent
                                                                  .withValues(
                                                                    alpha: 0.15,
                                                                  )
                                                            : (sesi.sudahCheckin &&
                                                                      sesi.status ==
                                                                          'Hadir'
                                                                  ? (isDark
                                                                        ? AppColors
                                                                              .hadirBgDark
                                                                        : AppColors
                                                                              .hadirBgLight)
                                                                  : (isDark
                                                                        ? const Color(
                                                                            0xFF451A03,
                                                                          )
                                                                        : const Color(
                                                                            0xFFFEF3C7,
                                                                          )))),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color:
                                                        sesi.isUjian &&
                                                            !sesi.sudahCheckin
                                                        ? (sesi.isUjianImni
                                                                  ? AppColors
                                                                        .amberAccent
                                                                  : Theme.of(
                                                                      context,
                                                                    ).colorScheme.primary)
                                                              .withValues(
                                                                alpha: 0.4,
                                                              )
                                                        : (sesi.isBebasKbm &&
                                                                  !sesi
                                                                      .sudahCheckin
                                                              ? AppColors
                                                                    .amberAccent
                                                                    .withValues(
                                                                      alpha:
                                                                          0.4,
                                                                    )
                                                              : (sesi.sudahCheckin &&
                                                                            sesi.status ==
                                                                                'Hadir'
                                                                        ? (isDark
                                                                              ? AppColors.hadirTextDark
                                                                              : const Color(
                                                                                  0xFF86EFAC,
                                                                                ))
                                                                        : (isDark
                                                                              ? AppColors.sakitTextDark
                                                                              : const Color(
                                                                                  0xFFFDE68A,
                                                                                )))
                                                                    .withValues(
                                                                      alpha:
                                                                          0.5,
                                                                    )),
                                                    width: 0.8,
                                                  ),
                                                ),
                                                child: Text(
                                                  sesi.isUjian &&
                                                          !sesi.sudahCheckin
                                                      ? (sesi.isUjianImni
                                                            ? '🎓 Ujian IMNI'
                                                            : '📝 Masa Ujian')
                                                      : (sesi.isBebasKbm &&
                                                                !sesi
                                                                    .sudahCheckin
                                                            ? '⏸ Bebas KBM'
                                                            : (sesi.sudahCheckin
                                                                  ? (sesi.status ==
                                                                            'Hadir'
                                                                        ? '✓ Hadir'
                                                                        : '● ${sesi.status}')
                                                                  : '● Belum Check-In')),
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        sesi.isUjian &&
                                                            !sesi.sudahCheckin
                                                        ? (sesi.isUjianImni
                                                              ? AppColors
                                                                    .amberAccent
                                                              : Theme.of(
                                                                  context,
                                                                ).colorScheme.primary)
                                                        : (sesi.isBebasKbm &&
                                                                  !sesi
                                                                      .sudahCheckin
                                                              ? AppColors
                                                                    .amberAccent
                                                              : (sesi.sudahCheckin &&
                                                                        sesi.status ==
                                                                            'Hadir'
                                                                    ? (isDark
                                                                          ? AppColors
                                                                                .hadirTextDark
                                                                          : AppColors
                                                                                .hadirTextLight)
                                                                    : (isDark
                                                                          ? AppColors
                                                                                .sakitTextDark
                                                                          : AppColors
                                                                                .sakitTextLight))),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            sesi.isEvent
                                                ? (sesi.namaKegiatan ??
                                                      sesi.mapel)
                                                : sesi.mapel,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            sesi.isEvent
                                                ? 'Agenda Kegiatan MDT • Sesi ${sesi.sesi ?? ""}'
                                                : 'Ruangan / Kelas: ${sesi.ruangan} • Guru: ${sesi.guruPengajar}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: isDark
                                                  ? const Color(0xFF8D9387)
                                                  : const Color(0xFF73796E),
                                            ),
                                          ),
                                          if (sesi.isBebasKbm) ...[
                                            const SizedBox(height: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 6,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppColors.amberAccent
                                                    .withValues(alpha: 0.12),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: AppColors.amberAccent
                                                      .withValues(alpha: 0.25),
                                                ),
                                              ),
                                              child: Row(
                                                children: [
                                                  const AppIcon(
                                                    icon: HugeIcons.strokeRoundedInformationCircle,
                                                    size: 14,
                                                    color:
                                                        AppColors.amberAccent,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Expanded(
                                                    child: Text(
                                                      sesi.keteranganBebasKbm !=
                                                                  null &&
                                                              sesi
                                                                  .keteranganBebasKbm!
                                                                  .isNotEmpty
                                                          ? 'Sesi Bebas KBM: ${sesi.keteranganBebasKbm}'
                                                          : 'Sesi Bebas KBM (Presensi tidak diberlakukan)',
                                                      style: TextStyle(
                                                        fontSize: 10.5,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: isDark
                                                            ? AppColors
                                                                  .amberAccent
                                                            : const Color(
                                                                0xFFB45309,
                                                              ),
                                                      ),
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                          if (sesi.isUjian) ...[
                                            const SizedBox(height: 8),
                                            _buildSessionUjianNotice(
                                              context: context,
                                              isDark: isDark,
                                              isImni: sesi.isUjianImni,
                                              namaUjian: sesi.namaUjian,
                                              isPanitiaImni: isPanitiaImni,
                                            ),
                                          ],
                                          if (sesi.isMilikWali &&
                                              !sesi.isEvent) ...[
                                            const SizedBox(height: 6),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: isDark
                                                    ? AppColors
                                                          .primaryContainerDark
                                                          .withValues(
                                                            alpha: 0.3,
                                                          )
                                                    : AppColors
                                                          .primaryContainerLight
                                                          .withValues(
                                                            alpha: 0.6,
                                                          ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: isDark
                                                      ? AppColors.primaryDark
                                                            .withValues(
                                                              alpha: 0.3,
                                                            )
                                                      : AppColors.primaryLight
                                                            .withValues(
                                                              alpha: 0.25,
                                                            ),
                                                ),
                                              ),
                                              child: Text(
                                                'Ruangan Binaan (Tanggung Jawab Wali Ruangan)',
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
                                          if (sesi.ustadzPenggantiNama !=
                                                  null &&
                                              !sesi.isEvent) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              'Digantikan (Badal): ${sesi.ustadzPenggantiNama}',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: isDark
                                                    ? AppColors.skyBlueAccent
                                                    : const Color(0xFF0284C7),
                                              ),
                                            ),
                                          ],
                                          if (sesi.keterangan != null &&
                                              sesi.keterangan!.isNotEmpty) ...[
                                            const SizedBox(height: 2),
                                            Text(
                                              'Catatan: ${sesi.keterangan}',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontStyle: FontStyle.italic,
                                                color: isDark
                                                    ? const Color(0xFF8D9387)
                                                    : const Color(0xFF73796E),
                                              ),
                                            ),
                                          ],
                                          const SizedBox(height: 14),

                                          // Actions Row
                                          if (!sesi.isBebasKbm &&
                                              !sesi.isUjian) ...[
                                            if (!sesi.sudahCheckin) ...[
                                              Row(
                                                children: [
                                                  // 1-Tap Quick Action "Check-In Hadir"
                                                  Expanded(
                                                    flex: 3,
                                                    child: ElevatedButton.icon(
                                                      onPressed: () async {
                                                        HapticHelper.medium();
                                                        final bool success;
                                                        if (sesi.isEvent) {
                                                          success = await presensi
                                                              .checkinKegiatanUstadz(
                                                                kalendarId:
                                                                    sesi.kalendarPendidikanId ??
                                                                    0,
                                                                sesi:
                                                                    sesi.sesi ??
                                                                    '',
                                                                status: 'Hadir',
                                                              );
                                                        } else {
                                                          success = await presensi
                                                              .checkinUstadz(
                                                                jadwalId: sesi
                                                                    .jadwalId,
                                                                status: 'Hadir',
                                                              );
                                                        }
                                                        if (context.mounted &&
                                                            success) {
                                                          ScaffoldMessenger.of(
                                                            context,
                                                          ).showSnackBar(
                                                            SnackBar(
                                                              content: Text(
                                                                sesi.isEvent
                                                                    ? 'Check-in Hadir Sesi ${sesi.sesi} berhasil!'
                                                                    : 'Check-in Hadir untuk ${sesi.guruPengajar} (${sesi.mapel}) berhasil!',
                                                              ),
                                                              backgroundColor:
                                                                  AppColors
                                                                      .hadirTextLight,
                                                              behavior:
                                                                  SnackBarBehavior
                                                                      .floating,
                                                              shape: RoundedRectangleBorder(
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      14,
                                                                    ),
                                                              ),
                                                            ),
                                                          );
                                                        }
                                                      },
                                                      icon: const AppIcon(
                                                        icon: HugeIcons.strokeRoundedTouch01,
                                                        size: 18,
                                                      ),
                                                      label: Text(
                                                        sesi.isEvent
                                                            ? 'Check-In Hadir'
                                                            : (sesi.isMilikWali
                                                                  ? 'Check-In (${sesi.guruPengajar.split(" ").first})'
                                                                  : 'Check-In Hadir'),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  // Opsi Badal / Izin / Sakit
                                                  Expanded(
                                                    flex: 2,
                                                    child: OutlinedButton(
                                                      onPressed: () =>
                                                          _showCheckinModal(
                                                            context,
                                                            sesi,
                                                          ),
                                                      child: Text(
                                                        sesi.isEvent
                                                            ? 'Izin / Sakit'
                                                            : 'Pengganti',
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ] else ...[
                                              // Sudah Check-In -> Tombol Ubah Status
                                              SizedBox(
                                                width: double.infinity,
                                                height: 38,
                                                child: OutlinedButton.icon(
                                                  onPressed: () =>
                                                      _showCheckinModal(
                                                        context,
                                                        sesi,
                                                      ),
                                                  icon: const AppIcon(
                                                    icon: HugeIcons.strokeRoundedNoteEdit,
                                                    size: 18,
                                                  ),
                                                  label: const Text(
                                                    'Ubah Status Presensi Sesi Ini',
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 16),
                              ],
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            ),
          ),
        ],
      ),
    );
  }
}
