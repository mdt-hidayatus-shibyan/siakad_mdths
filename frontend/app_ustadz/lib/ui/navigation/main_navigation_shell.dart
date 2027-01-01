import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:mdt_hidayatus_shibyan_mobile/ui/widgets/app_icon.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/services/bell_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/haptic_helper.dart';
import '../../core/utils/responsive_layout.dart';
import '../../providers/akademik_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/panitia_ikhtibar_provider.dart';
import '../tabs/home/home_tab.dart';
import '../tabs/presensi/presensi_tab.dart';
import '../tabs/pelanggaran/pelanggaran_tab.dart';
import '../tabs/ujian/ujian_tab.dart';
import '../tabs/akun/akun_tab.dart';

class MainNavigationShell extends StatefulWidget {
  final int initialIndex;
  const MainNavigationShell({super.key, this.initialIndex = 0});

  static void navigateTo(
    BuildContext context,
    int tabIndex, {
    int? subTabIndex,
  }) {
    final state = context.findAncestorStateOfType<_MainNavigationShellState>();
    state?.navigateToTab(tabIndex, subTabIndex: subTabIndex);
  }

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell>
    with WidgetsBindingObserver {
  late int _currentIndex;
  int _presensiSubTab = 0;
  int _ujianSubTab = 0;
  StreamSubscription<BellEvent>? _bellSub;
  Timer? _evaluasiPollTimer;
  final List<GlobalKey<NavigatorState>> _secondaryNavKeys = List.generate(
    5,
    (_) => GlobalKey<NavigatorState>(),
  );

  Future<T?> _openInSecondaryPane<T>(
    WidgetBuilder builder, {
    bool replaceRoot = true,
  }) {
    final nav = _secondaryNavKeys[_currentIndex].currentState;
    if (nav == null) {
      return Navigator.push<T>(
        context,
        MaterialPageRoute<T>(builder: builder),
      );
    }
    if (replaceRoot) {
      nav.popUntil((route) => route.isFirst);
    }
    return nav.push<T>(MaterialPageRoute<T>(builder: builder));
  }

  void navigateToTab(int tabIndex, {int? subTabIndex}) {
    HapticHelper.segmentTick();
    setState(() {
      if (subTabIndex != null && tabIndex == 1) {
        _presensiSubTab = subTabIndex;
      } else if (subTabIndex != null && tabIndex == 3) {
        _ujianSubTab = subTabIndex;
      }
      _currentIndex = tabIndex;
    });
  }

  List<Widget> get _tabs => [
    HomeTab(
      onNavigateToPresensiGuru: () => navigateToTab(1, subTabIndex: 1),
      onNavigateToPresensiMurid: () => navigateToTab(1, subTabIndex: 0),
      onNavigateToUjian: ({int subTabIndex = 0}) =>
          navigateToTab(3, subTabIndex: subTabIndex),
    ),
    PresensiTab(
      key: ValueKey('presensi_tab_$_presensiSubTab'),
      initialSubTab: _presensiSubTab,
      onNavigateToUjian: () => _onTabSelected(3),
    ),
    const PelanggaranTab(),
    UjianTab(
      key: ValueKey('ujian_tab_$_ujianSubTab'),
      initialSubTab: _ujianSubTab,
    ),
    const AkunTab(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _currentIndex = widget.initialIndex;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final akademik = context.read<AkademikProvider>();
      akademik.fetchJadwalPelajaran();
      akademik.fetchKalendar();
      _checkEvaluasiIkhtibarNotifications();
    });

    _bellSub = BellService.instance.onBellEvent.listen((event) {
      if (mounted) {
        _showBellModal(event);
      }
    });

    _evaluasiPollTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _checkEvaluasiIkhtibarNotifications(),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkEvaluasiIkhtibarNotifications();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _bellSub?.cancel();
    _evaluasiPollTimer?.cancel();
    super.dispose();
  }

  Future<void> _checkEvaluasiIkhtibarNotifications() async {
    if (!mounted) return;
    final user = context.read<AuthProvider>().user;
    if (user == null || user.id <= 0) return;

    await context
        .read<PanitiaIkhtibarProvider>()
        .checkEvaluasiNotifications(userId: user.id);
  }

  void _showBellModal(BellEvent event) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final isJam1 = event.jam == 1;

    showModalBottomSheet(
      context: context,
      isDismissible: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            decoration: BoxDecoration(
              color: isDark
                  ? colorScheme.surfaceContainerHigh
                  : colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: isDark
                    ? colorScheme.outlineVariant.withValues(alpha: 0.3)
                    : colorScheme.outlineVariant.withValues(alpha: 0.6),
                width: 0.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.black12,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: (isJam1
                            ? colorScheme.primary
                            : AppColors.amberAccent)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: AppIcon(
                    icon: HugeIcons.strokeRoundedNotification02,
                    color: isJam1
                        ? colorScheme.primary
                        : AppColors.amberAccent,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  event.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  event.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          BellService.instance.stopSound();
                          Navigator.pop(ctx);
                        },
                        child: const Text('Tutup'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          BellService.instance.stopSound();
                          Navigator.pop(ctx);
                          _onTabSelected(1);
                        },
                        icon: const AppIcon(icon: HugeIcons.strokeRoundedUserCheck01, size: 18),
                        label: const Text('Buka Presensi'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onTabSelected(int index) {
    if (_currentIndex != index) {
      HapticHelper.segmentTick();
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= ResponsiveBreakpoints.tablet;
        final isThreePane =
            constraints.maxWidth >= ResponsiveBreakpoints.threePane;
        final isExtended =
            constraints.maxWidth >= ResponsiveBreakpoints.extendedRail;
        final bodyStack = IndexedStack(index: _currentIndex, children: _tabs);

        if (!isTablet) {
          return TabletWorkspaceScope(
            isThreePane: false,
            isInsideSecondaryPane: false,
            openInSecondaryPane: null,
            child: Scaffold(
              extendBody: true,
              body: bodyStack,
              bottomNavigationBar: _buildFloatingBottomBar(
                context,
                colorScheme,
                isDark,
              ),
            ),
          );
        }

        // Layer 1 (Menu): NavigationRail di sisi kiri
        final menuRail = Material(
          color: colorScheme.surfaceContainerLow,
          child: SafeArea(
            right: false,
            child: NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: _onTabSelected,
              extended: isExtended,
              minWidth: 80,
              minExtendedWidth: 196,
              labelType: isExtended
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              backgroundColor: colorScheme.surfaceContainerLow,
              indicatorColor: colorScheme.primaryContainer,
              leading: isExtended
                  ? SizedBox(
                      width: 196,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12, bottom: 18),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 80,
                              child: Center(
                                child: Image.asset(
                                  'assets/logo_app_ustadz.png',
                                  width: 40,
                                  height: 40,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'Ustadz',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      height: 1.1,
                                    ),
                                  ),
                                  Text(
                                    'MDTHS',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(8, 12, 8, 18),
                      child: Image.asset(
                        'assets/logo_app_ustadz.png',
                        width: 42,
                        height: 42,
                        fit: BoxFit.contain,
                      ),
                    ),
              destinations: const [
                NavigationRailDestination(
                  icon: AppIcon(icon: HugeIcons.strokeRoundedHome01),
                  selectedIcon: AppIcon(icon: HugeIcons.strokeRoundedHome01),
                  label: Text('Beranda'),
                ),
                NavigationRailDestination(
                  icon: AppIcon(icon: HugeIcons.strokeRoundedUserCheck01),
                  selectedIcon: AppIcon(icon: HugeIcons.strokeRoundedUserCheck01),
                  label: Text('Presensi'),
                ),
                NavigationRailDestination(
                  icon: AppIcon(icon: HugeIcons.strokeRoundedAlert02),
                  selectedIcon: AppIcon(icon: HugeIcons.strokeRoundedAlert02),
                  label: Text('Pelanggaran'),
                ),
                NavigationRailDestination(
                  icon: AppIcon(icon: HugeIcons.strokeRoundedTask01),
                  selectedIcon: AppIcon(icon: HugeIcons.strokeRoundedTaskDone01),
                  label: Text('Ujian'),
                ),
                NavigationRailDestination(
                  icon: AppIcon(icon: HugeIcons.strokeRoundedUser),
                  selectedIcon: AppIcon(icon: HugeIcons.strokeRoundedUser),
                  label: Text('Akun'),
                ),
              ],
            ),
          ),
        );

        // Mode Tablet Portrait (2 Layer: Menu + Halaman 1)
        if (!isThreePane) {
          return TabletWorkspaceScope(
            isThreePane: false,
            isInsideSecondaryPane: false,
            openInSecondaryPane: null,
            child: Scaffold(
              body: Row(
                children: [
                  menuRail,
                  VerticalDivider(
                    thickness: 1,
                    width: 1,
                    color: colorScheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                  Expanded(child: bodyStack),
                ],
              ),
            ),
          );
        }

        // Mode Tablet 3-Layer (Layer 1: Menu | Layer 2: Halaman 1 | Layer 3: Halaman 2)
        final rootMq = MediaQuery.of(context);
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            final activeSecondaryNav =
                _secondaryNavKeys[_currentIndex].currentState;
            if (activeSecondaryNav != null && activeSecondaryNav.canPop()) {
              activeSecondaryNav.pop();
            } else if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              SystemNavigator.pop();
            }
          },
          child: Scaffold(
            body: Row(
              children: [
                // LAYER 1: MENU
                menuRail,
                VerticalDivider(
                  thickness: 1,
                  width: 1,
                  color: colorScheme.outlineVariant.withValues(alpha: 0.45),
                ),

                // LAYER 2: HALAMAN 1 (Tab Utama)
                Expanded(
                  flex: 5,
                  child: LayoutBuilder(
                    builder: (ctx, pane1Box) {
                      return MediaQuery(
                        data: rootMq.copyWith(
                          size: Size(pane1Box.maxWidth, pane1Box.maxHeight),
                        ),
                        child: TabletWorkspaceScope(
                          isThreePane: true,
                          isInsideSecondaryPane: false,
                          openInSecondaryPane: _openInSecondaryPane,
                          child: bodyStack,
                        ),
                      );
                    },
                  ),
                ),
                VerticalDivider(
                  thickness: 1,
                  width: 1,
                  color: colorScheme.outlineVariant.withValues(alpha: 0.45),
                ),

                // LAYER 3: HALAMAN 2 (Detail / Form / Sub-Modul Aktif)
                Expanded(
                  flex: 6,
                  child: Material(
                    color: theme.scaffoldBackgroundColor,
                    child: LayoutBuilder(
                      builder: (ctx, pane2Box) {
                        return MediaQuery(
                          data: rootMq.copyWith(
                            size: Size(pane2Box.maxWidth, pane2Box.maxHeight),
                          ),
                          child: TabletWorkspaceScope(
                            isThreePane: true,
                            isInsideSecondaryPane: true,
                            openInSecondaryPane: _openInSecondaryPane,
                            child: IndexedStack(
                              index: _currentIndex,
                              children: List.generate(5, (tabIdx) {
                                return ClipRect(
                                  child: Navigator(
                                    key: _secondaryNavKeys[tabIdx],
                                    onGenerateRoute: (_) => MaterialPageRoute(
                                      builder: (_) =>
                                          _SecondaryPanePlaceholder(
                                            tabIndex: tabIdx,
                                          ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFloatingBottomBar(
    BuildContext context,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final scaffoldBg = theme.scaffoldBackgroundColor;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    // Pada mobile web / device tanpa inset, 12dp agar melayang rapat & pas
    // Pada device dengan gesture pill/3-button, float 8dp di atas inset sistem
    final effectiveBottomMargin = math.max(12.0, bottomInset + 8.0);
    final totalBarHeight = 66.0 + effectiveBottomMargin;
    final scrimHeight = totalBarHeight + 45.0;

    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1.0,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          // 1. Lapisan Gradien Halus di Belakang Navigation Bar (melembutkan konten saat digulir di bawah)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: scrimHeight,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      scaffoldBg.withValues(alpha: 0.0),
                      scaffoldBg.withValues(alpha: 0.45),
                      scaffoldBg.withValues(alpha: 0.85),
                      scaffoldBg.withValues(alpha: 0.99),
                    ],
                    stops: const [0.0, 0.35, 0.65, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // 2. Floating Navigation Bar dengan Efek Frosted Glass Blur (BackdropFilter)
          Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, effectiveBottomMargin),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.10),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: isDark
                        ? colorScheme.outlineVariant.withValues(alpha: 0.18)
                        : Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, -1),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                  child: Container(
                    height: 66,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                    decoration: BoxDecoration(
                      color: isDark
                          ? colorScheme.surfaceContainerHigh.withValues(alpha: 0.94)
                          : colorScheme.surfaceContainerHighest.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: isDark
                            ? colorScheme.outlineVariant.withValues(alpha: 0.35)
                            : colorScheme.outlineVariant.withValues(alpha: 0.30),
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        _buildNavItem(
                          index: 0,
                          icon: HugeIcons.strokeRoundedHome01,
                          selectedIcon: HugeIcons.strokeRoundedHome01,
                          label: 'Beranda',
                          colorScheme: colorScheme,
                          isDark: isDark,
                        ),
                        _buildNavItem(
                          index: 1,
                          icon: HugeIcons.strokeRoundedUserCheck01,
                          selectedIcon: HugeIcons.strokeRoundedUserCheck01,
                          label: 'Presensi',
                          colorScheme: colorScheme,
                          isDark: isDark,
                        ),
                        _buildNavItem(
                          index: 2,
                          icon: HugeIcons.strokeRoundedAlert02,
                          selectedIcon: HugeIcons.strokeRoundedAlert02,
                          label: 'Pelanggaran',
                          colorScheme: colorScheme,
                          isDark: isDark,
                        ),
                        _buildNavItem(
                          index: 3,
                          icon: HugeIcons.strokeRoundedTask01,
                          selectedIcon: HugeIcons.strokeRoundedTaskDone01,
                          label: 'Ujian',
                          colorScheme: colorScheme,
                          isDark: isDark,
                        ),
                        _buildNavItem(
                          index: 4,
                          icon: HugeIcons.strokeRoundedUser,
                          selectedIcon: HugeIcons.strokeRoundedUser,
                          label: 'Akun',
                          colorScheme: colorScheme,
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required List<List<dynamic>> icon,
    required List<List<dynamic>> selectedIcon,
    required String label,
    required ColorScheme colorScheme,
    required bool isDark,
  }) {
    final isSelected = _currentIndex == index;
    final inactiveColor = isDark
        ? const Color(0xFF90968B)
        : const Color(0xFF6B7265);
    final activeBgColor = isDark
        ? colorScheme.primary.withValues(alpha: 0.20)
        : colorScheme.primary.withValues(alpha: 0.12);
    final activeBorderColor = isDark
        ? colorScheme.primary.withValues(alpha: 0.32)
        : colorScheme.primary.withValues(alpha: 0.20);

    return Expanded(
      child: M3ScaleOnPress(
        onTap: () => _onTabSelected(index),
        pressedScale: 0.94,
        borderRadius: BorderRadius.circular(18),
        enableFeedback: false,
        child: AnimatedContainer(
          duration: AppMotion.durationShort2,
          curve: AppMotion.emphasized,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: isSelected ? activeBgColor : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected ? activeBorderColor : Colors.transparent,
              width: 1.0,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.05 : 1.0,
                duration: AppMotion.durationShort2,
                curve: AppMotion.emphasized,
                child: AppIcon(
                  icon: isSelected ? selectedIcon : icon,
                  size: 21,
                  color: isSelected ? colorScheme.primary : inactiveColor,
                ),
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: AppMotion.durationShort2,
                curve: AppMotion.emphasized,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? colorScheme.primary : inactiveColor,
                  letterSpacing: -0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tampilan default Layer 3 (Halaman 2) saat belum ada menu, form, atau detail yang dipilih.
class _SecondaryPanePlaceholder extends StatelessWidget {
  final int tabIndex;
  const _SecondaryPanePlaceholder({required this.tabIndex});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final (List<List<dynamic>> icon, String title, String subtitle) = switch (tabIndex) {
      0 => (
        HugeIcons.strokeRoundedDashboardSquare02,
        'Area Kerja & Detail',
        'Pilih pengumuman, jadwal presensi, menu cepat, atau modul kepanitiaan di Halaman 1 untuk langsung membukanya di sini.',
      ),
      1 => (
        HugeIcons.strokeRoundedUserCheck01,
        'Form Presensi & Badal',
        'Ketuk sesi kelas di sebelah kiri untuk langsung mengisi atau mengubah presensi murid di panel ini.',
      ),
      2 => (
        HugeIcons.strokeRoundedJusticeScale01,
        'Detail & Catatan Pelanggaran',
        'Pilih data pelanggaran atau referensi di sebelah kiri untuk melihat rincian di sini.',
      ),
      3 => (
        HugeIcons.strokeRoundedTaskDone01,
        'Form Penilaian & Ujian',
        'Pilih mata pelajaran pada tab Input Nilai di sebelah kiri untuk langsung menginput nilai ujian di sini.',
      ),
      _ => (
        HugeIcons.strokeRoundedPreferenceHorizontal,
        'Pengaturan & Pusat Laporan',
        'Pilih Laporan, Pengingat Bel, Izin Aplikasi, Bantuan, atau Tentang Aplikasi di sebelah kiri untuk membukanya di sini.',
      ),
    };

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(
                      alpha: isDark ? 0.45 : 0.65,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: AppIcon(icon: icon, size: 34, color: cs.primary),
                ),
                const SizedBox(height: 18),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
