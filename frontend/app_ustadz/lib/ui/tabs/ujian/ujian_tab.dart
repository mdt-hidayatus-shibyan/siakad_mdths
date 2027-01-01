import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/segmented_tab_bar.dart';
import 'input_nilai_tab_view.dart';
import 'jadwal_ujian_tab_view.dart';
import 'persyaratan_ujian_tab_view.dart';
import 'presensi_ujian_tab_view.dart';

class UjianTab extends StatefulWidget {
  final int initialSubTab;

  const UjianTab({super.key, this.initialSubTab = 0});

  @override
  State<UjianTab> createState() => _UjianTabState();
}

class _UjianTabState extends State<UjianTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialSubTab.clamp(0, 3),
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

  @override
  void didUpdateWidget(covariant UjianTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextIdx = widget.initialSubTab.clamp(0, 3);
    if (oldWidget.initialSubTab != widget.initialSubTab &&
        _tabController.index != nextIdx) {
      _tabController.animateTo(nextIdx);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: const CustomAppBar(titleText: 'Ujian Madrasah'),
      body: Column(
        children: [
          // Segmented Navigation Pill (4 Tabs)
          SegmentedTabBar(
            selectedIndex: _tabController.index,
            onTabChanged: (idx) {
              _tabController.animateTo(idx);
              setState(() {});
            },
            items: [
              SegmentedTabItem(
                activeIcon: HugeIcons.strokeRoundedCalendar03,
                inactiveIcon: HugeIcons.strokeRoundedCalendar03,
                label: 'Jadwal',
                activeColor: isDark
                    ? AppColors.primaryDark
                    : AppColors.primaryLight,
              ),
              SegmentedTabItem(
                activeIcon: HugeIcons.strokeRoundedSecurityCheck,
                inactiveIcon: HugeIcons.strokeRoundedSecurityCheck,
                label: 'Syarat',
                activeColor: isDark
                    ? AppColors.primaryDark
                    : AppColors.primaryLight,
              ),
              SegmentedTabItem(
                activeIcon: HugeIcons.strokeRoundedCheckList,
                inactiveIcon: HugeIcons.strokeRoundedCheckList,
                label: 'Presensi',
                activeColor: isDark
                    ? AppColors.primaryDark
                    : AppColors.primaryLight,
              ),
              SegmentedTabItem(
                activeIcon: HugeIcons.strokeRoundedFileEdit,
                inactiveIcon: HugeIcons.strokeRoundedNoteEdit,
                label: 'Input Nilai',
                activeColor: isDark
                    ? AppColors.primaryDark
                    : AppColors.primaryLight,
              ),
            ],
          ),

          // Tab Views
          Expanded(
            child: ResponsiveCenter(
              maxWidth: 1140,
              child: TabBarView(
                controller: _tabController,
                children: const [
                  JadwalUjianTabView(),
                  PersyaratanUjianTabView(),
                  PresensiUjianTabView(),
                  InputNilaiTabView(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
