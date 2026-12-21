import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/segmented_tab_bar.dart';
import '../kas/kas_ruangan_screen.dart';
import '../tagihan/tagihan_screen.dart';

class KeuanganTab extends StatefulWidget {
  final int initialSubTab;

  const KeuanganTab({super.key, this.initialSubTab = 0});

  @override
  State<KeuanganTab> createState() => _KeuanganTabState();
}

class _KeuanganTabState extends State<KeuanganTab> {
  late int _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialSubTab.clamp(0, 2);
  }

  @override
  void didUpdateWidget(covariant KeuanganTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSubTab != widget.initialSubTab) {
      setState(() {
        _selectedTab = widget.initialSubTab.clamp(0, 2);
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
        titleText: 'Keuangan Ruangan',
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
                activeIcon: Icons.account_balance_wallet_rounded,
                inactiveIcon: Icons.account_balance_wallet_outlined,
                label: 'Kas',
                activeColor: accent,
              ),
              SegmentedTabItem(
                activeIcon: Icons.receipt_long_rounded,
                inactiveIcon: Icons.receipt_long_outlined,
                label: 'Non-SPP',
                activeColor: accent,
              ),
              SegmentedTabItem(
                activeIcon: Icons.calendar_month_rounded,
                inactiveIcon: Icons.calendar_month_outlined,
                label: 'SPP (Lihat)',
                activeColor: accent,
              ),
            ],
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedTab,
              children: [
                const KasRuanganScreen(embedded: true),
                TagihanScreen(
                  key: const ValueKey('non_spp_embedded'),
                  embedded: true,
                  hideInternalTabBar: true,
                  initialRuanganId: user?.ruanganSekretarisId,
                  initialTabIndex: 1,
                ),
                TagihanScreen(
                  key: const ValueKey('spp_embedded'),
                  embedded: true,
                  hideInternalTabBar: true,
                  initialRuanganId: user?.ruanganSekretarisId,
                  initialTabIndex: 0,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
