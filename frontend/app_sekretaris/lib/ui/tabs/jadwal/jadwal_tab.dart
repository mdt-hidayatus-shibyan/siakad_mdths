import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/segmented_tab_bar.dart';
import '../akademik/jadwal_pelajaran_screen.dart';
import '../ujian/jadwal_ujian_tab_view.dart';

class JadwalTab extends StatefulWidget {
  final int initialSubTab;

  const JadwalTab({super.key, this.initialSubTab = 0});

  @override
  State<JadwalTab> createState() => _JadwalTabState();
}

class _JadwalTabState extends State<JadwalTab> {
  late int _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialSubTab.clamp(0, 1);
  }

  @override
  void didUpdateWidget(covariant JadwalTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSubTab != widget.initialSubTab) {
      setState(() {
        _selectedTab = widget.initialSubTab.clamp(0, 1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = context.watch<AuthProvider>().user;
    final accent = isDark ? AppColors.primaryDark : AppColors.primaryLight;

    return Scaffold(
      appBar: CustomAppBar(
        titleText: 'Jadwal Ruangan',
        subtitleText: user?.ruanganSekretaris ?? 'Ruangan Binaan',
      ),
      body: Column(
        children: [
          SegmentedTabBar(
            selectedIndex: _selectedTab,
            onTabChanged: (idx) {
              setState(() => _selectedTab = idx);
            },
            items: [
              SegmentedTabItem(
                activeIcon: Icons.calendar_today_rounded,
                inactiveIcon: Icons.calendar_today_outlined,
                label: 'Jadwal Pelajaran',
                activeColor: accent,
              ),
              SegmentedTabItem(
                activeIcon: Icons.assignment_rounded,
                inactiveIcon: Icons.assignment_outlined,
                label: 'Jadwal Ujian',
                activeColor: accent,
              ),
            ],
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedTab,
              children: const [
                JadwalPelajaranScreen(embedded: true),
                JadwalUjianTabView(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
