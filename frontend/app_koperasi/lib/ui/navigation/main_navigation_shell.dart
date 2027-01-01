import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/haptic_helper.dart';
import '../../core/utils/responsive_layout.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/pos_provider.dart';
import '../tabs/akun/akun_tab.dart';
import '../tabs/home/home_tab.dart';
import '../tabs/inventaris/inventaris_tab.dart';
import '../tabs/pos/pos_tab.dart';
import '../tabs/transaksi/transaksi_tab.dart';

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

class _MainNavigationShellState extends State<MainNavigationShell> {
  late int _currentIndex;
  int _transaksiFilterTab = 0;
  int _inventarisSubTab = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DashboardProvider>().fetchDashboard();
      context.read<PosProvider>().fetchKatalog();
    });
  }

  void navigateToTab(int tabIndex, {int? subTabIndex}) {
    HapticHelper.segmentTick();
    setState(() {
      if (tabIndex == 2 && subTabIndex != null) {
        _transaksiFilterTab = subTabIndex;
      } else if (tabIndex == 3 && subTabIndex != null) {
        _inventarisSubTab = subTabIndex;
      }
      _currentIndex = tabIndex;
    });
  }

  List<Widget> get _tabs => [
    HomeTab(
      onOpenPos: () => navigateToTab(1),
      onOpenPiutang: () => navigateToTab(2, subTabIndex: 1),
      onOpenInventaris: ({int subTab = 0}) =>
          navigateToTab(3, subTabIndex: subTab),
    ),
    const PosTab(),
    TransaksiTab(
      key: ValueKey('transaksi_$_transaksiFilterTab'),
      initialFilterTab: _transaksiFilterTab,
    ),
    InventarisTab(
      key: ValueKey('inventaris_$_inventarisSubTab'),
      initialSubTab: _inventarisSubTab,
    ),
    const AkunTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final cartQty = context.select<PosProvider, int>((p) => p.totalQty);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= ResponsiveBreakpoints.tablet;
        final isExtended =
            constraints.maxWidth >= ResponsiveBreakpoints.extendedRail;

        final bodyStack = IndexedStack(
          index: _currentIndex,
          children: _tabs,
        );

        if (!isTablet) {
          return Scaffold(
            body: bodyStack,
            bottomNavigationBar: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (idx) => navigateToTab(idx),
              backgroundColor: cs.surfaceContainerLow,
              indicatorColor: cs.primaryContainer,
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.storefront_outlined),
                  selectedIcon: Icon(Icons.storefront_rounded),
                  label: 'Beranda',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: cartQty > 0,
                    label: Text('$cartQty'),
                    child: const Icon(Icons.point_of_sale_outlined),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: cartQty > 0,
                    label: Text('$cartQty'),
                    child: const Icon(Icons.point_of_sale_rounded),
                  ),
                  label: 'Kasir POS',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long_rounded),
                  label: 'Transaksi',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  selectedIcon: Icon(Icons.inventory_2_rounded),
                  label: 'Inventaris',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Akun',
                ),
              ],
            ),
          );
        }

        // Tablet / Wide Layout: NavigationRail on the left
        return Scaffold(
          body: Row(
            children: [
              Material(
                color: cs.surfaceContainerLow,
                child: SafeArea(
                  right: false,
                  child: NavigationRail(
                    selectedIndex: _currentIndex,
                    onDestinationSelected: (idx) => navigateToTab(idx),
                    extended: isExtended,
                    minWidth: 84,
                    minExtendedWidth: 214,
                    labelType: isExtended
                        ? NavigationRailLabelType.none
                        : NavigationRailLabelType.all,
                    backgroundColor: cs.surfaceContainerLow,
                    indicatorColor: cs.primaryContainer,
                    leading: Padding(
                      padding: EdgeInsets.fromLTRB(
                        isExtended ? 14 : 8,
                        12,
                        isExtended ? 14 : 8,
                        18,
                      ),
                      child: isExtended
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.asset(
                                    'assets/app_koperasi_icon.png',
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: cs.primaryContainer,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        Icons.point_of_sale_rounded,
                                        color: cs.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Koperasi',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        height: 1.1,
                                      ),
                                    ),
                                    Text(
                                      'POS MDTHS',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.asset(
                                'assets/app_koperasi_icon.png',
                                width: 42,
                                height: 42,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: cs.primaryContainer,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    Icons.point_of_sale_rounded,
                                    color: cs.primary,
                                  ),
                                ),
                              ),
                            ),
                    ),
                    destinations: [
                      const NavigationRailDestination(
                        icon: Icon(Icons.storefront_outlined),
                        selectedIcon: Icon(Icons.storefront_rounded),
                        label: Text('Beranda'),
                      ),
                      NavigationRailDestination(
                        icon: Badge(
                          isLabelVisible: cartQty > 0,
                          label: Text('$cartQty'),
                          child: const Icon(Icons.point_of_sale_outlined),
                        ),
                        selectedIcon: Badge(
                          isLabelVisible: cartQty > 0,
                          label: Text('$cartQty'),
                          child: const Icon(Icons.point_of_sale_rounded),
                        ),
                        label: const Text('Kasir POS'),
                      ),
                      const NavigationRailDestination(
                        icon: Icon(Icons.receipt_long_outlined),
                        selectedIcon: Icon(Icons.receipt_long_rounded),
                        label: Text('Transaksi'),
                      ),
                      const NavigationRailDestination(
                        icon: Icon(Icons.inventory_2_outlined),
                        selectedIcon: Icon(Icons.inventory_2_rounded),
                        label: Text('Inventaris'),
                      ),
                      const NavigationRailDestination(
                        icon: Icon(Icons.person_outline_rounded),
                        selectedIcon: Icon(Icons.person_rounded),
                        label: Text('Akun'),
                      ),
                    ],
                  ),
                ),
              ),
              VerticalDivider(
                thickness: 1,
                width: 1,
                color: cs.outlineVariant.withValues(alpha: 0.45),
              ),
              Expanded(child: bodyStack),
            ],
          ),
        );
      },
    );
  }
}
