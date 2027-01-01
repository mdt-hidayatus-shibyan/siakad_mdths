import 'package:flutter/material.dart';

/// Breakpoints adaptif berbasis lebar area jendela/konten yang tersedia.
class ResponsiveBreakpoints {
  ResponsiveBreakpoints._();

  /// Tablet portrait / layar lipat / split-screen (2 layer: Menu + Halaman 1).
  static const double tablet = 600.0;

  /// Mode 3 layer penuh (Layer 1: Menu | Layer 2: Halaman 1 | Layer 3: Halaman 2).
  static const double threePane = 820.0;

  /// Tablet landscape lebar.
  static const double wideTablet = 900.0;

  /// NavigationRail diperluas dengan label samping di mode 3 layer.
  static const double extendedRail = 1220.0;
}

typedef SecondaryPaneOpener = Future<T?> Function<T>(
  WidgetBuilder builder, {
  bool replaceRoot,
});

/// InheritedWidget yang menghubungkan Layer 2 (Halaman 1) dan Layer 3 (Halaman 2)
/// pada tampilan tablet 3-layer di `MainNavigationShell`.
class TabletWorkspaceScope extends InheritedWidget {
  final bool isThreePane;
  final bool isInsideSecondaryPane;
  final SecondaryPaneOpener? openInSecondaryPane;

  const TabletWorkspaceScope({
    super.key,
    required this.isThreePane,
    required this.isInsideSecondaryPane,
    required this.openInSecondaryPane,
    required super.child,
  });

  static TabletWorkspaceScope? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<TabletWorkspaceScope>();
  }

  @override
  bool updateShouldNotify(covariant TabletWorkspaceScope oldWidget) {
    return isThreePane != oldWidget.isThreePane ||
        isInsideSecondaryPane != oldWidget.isInsideSecondaryPane;
  }
}

class ResponsiveLayout {
  ResponsiveLayout._();

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= ResponsiveBreakpoints.tablet;

  static bool isThreePane(BuildContext context) =>
      TabletWorkspaceScope.of(context)?.isThreePane ?? false;

  static bool isWideTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= ResponsiveBreakpoints.wideTablet;

  static double horizontalPadding(double maxWidth) {
    if (maxWidth >= ResponsiveBreakpoints.wideTablet) return 24.0;
    if (maxWidth >= ResponsiveBreakpoints.tablet) return 20.0;
    return 16.0;
  }

  /// Bottom inset untuk konten scrollable di dalam MainNavigationShell:
  /// pada HP ada floating bottom bar (88dp), sedangkan pada tablet pakai NavigationRail (24dp).
  static double shellBottomPadding(BuildContext context) {
    final safeBottom = MediaQuery.of(context).padding.bottom;
    final scope = TabletWorkspaceScope.of(context);
    if (scope != null && (scope.isThreePane || isTablet(context))) {
      return safeBottom + 24.0;
    }
    return isTablet(context) ? safeBottom + 24.0 : safeBottom + 88.0;
  }

  static int gridColumns(
    double maxWidth, {
    double minCardWidth = 340.0,
    int maxColumns = 3,
  }) {
    if (maxWidth < 680) return 1;
    final calculated = (maxWidth / minCardWidth).floor();
    return calculated.clamp(2, maxColumns);
  }

  /// Membuka halaman (form, detail, atau sub-modul) secara adaptif:
  /// - Mode Tablet 3-Layer:
  ///   * Jika dipanggil dari Layer 2 (Halaman 1) -> membuka langsung di Layer 3 (Halaman 2)
  ///     berdampingan permanen tanpa overlay gelap.
  ///   * Jika dipanggil dari dalam Layer 3 (Halaman 2) -> push bertingkat di dalam Layer 3
  ///     dengan tombol kembali ke halaman sebelumnya di Layer 3.
  /// - Mode HP / Portrait sempit -> navigasi standar `Navigator.push`.
  static Future<T?> openFormScreen<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    double maxWidth = 600.0,
  }) {
    final scope = TabletWorkspaceScope.of(context);
    if (scope != null && scope.isThreePane) {
      if (scope.isInsideSecondaryPane) {
        return Navigator.push<T>(
          context,
          MaterialPageRoute<T>(builder: builder),
        );
      }
      if (scope.openInSecondaryPane != null) {
        return scope.openInSecondaryPane!<T>(builder, replaceRoot: true);
      }
    }

    return Navigator.push<T>(
      context,
      MaterialPageRoute<T>(builder: builder),
    );
  }

  /// Alias semantik untuk membuka sub-halaman/detail/form ke Layer 3 (Halaman 2) di tablet.
  static Future<T?> openSecondaryPage<T>(
    BuildContext context, {
    required WidgetBuilder builder,
  }) {
    return openFormScreen<T>(context, builder: builder);
  }

  /// Membuka form/detail berbasis sheet secara adaptif:
  /// - Saat berada di dalam Layer 3 (Halaman 2) pada tablet, sheet muncul lokal
  ///   di dalam Layer 3 saja (`useRootNavigator: false`) sehingga Layer 1 & Layer 2 tetap bersih.
  /// - Di HP, tampil sebagai modal bottom sheet standar.
  static Future<T?> openFormSheet<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    double maxWidth = 560.0,
    Color? backgroundColor,
    ShapeBorder? shape,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: false,
      backgroundColor: backgroundColor ?? Colors.transparent,
      shape: shape,
      constraints: BoxConstraints(maxWidth: maxWidth),
      builder: builder,
    );
  }
}

/// Membatasi lebar maksimum dan menengahkan konten di layar tablet/lebar.
class ResponsiveCenter extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = 1160.0,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    );
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    return Align(
      alignment: Alignment.topCenter,
      child: content,
    );
  }
}

/// Menyusun daftar kartu bertinggi dinamis ke dalam 1–3 kolom di dalam parent scrollable
/// tanpa menimbulkan overflow maupun konflik nested scroll.
class ResponsiveCardGrid extends StatelessWidget {
  final List<Widget> children;
  final int columns;
  final double columnSpacing;
  final double rowSpacing;

  const ResponsiveCardGrid({
    super.key,
    required this.children,
    required this.columns,
    this.columnSpacing = 12.0,
    this.rowSpacing = 10.0,
  });

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    if (columns <= 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: rowSpacing),
            children[i],
          ],
        ],
      );
    }

    final rowCount = (children.length + columns - 1) ~/ columns;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int r = 0; r < rowCount; r++) ...[
          if (r > 0) SizedBox(height: rowSpacing),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int c = 0; c < columns; c++) ...[
                if (c > 0) SizedBox(width: columnSpacing),
                Expanded(
                  child: (r * columns + c) < children.length
                      ? children[r * columns + c]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

/// ListView lazy multi-kolom untuk kartu bertinggi dinamis.
class ResponsiveMultiColumnList extends StatelessWidget {
  final int itemCount;
  final int columns;
  final IndexedWidgetBuilder itemBuilder;
  final EdgeInsetsGeometry padding;
  final double columnSpacing;
  final double rowSpacing;
  final ScrollPhysics? physics;

  const ResponsiveMultiColumnList({
    super.key,
    required this.itemCount,
    required this.columns,
    required this.itemBuilder,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 24),
    this.columnSpacing = 12,
    this.rowSpacing = 10,
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    if (columns <= 1) {
      return ListView.separated(
        physics: physics ?? const AlwaysScrollableScrollPhysics(),
        padding: padding,
        itemCount: itemCount,
        separatorBuilder: (_, _) => SizedBox(height: rowSpacing),
        itemBuilder: itemBuilder,
      );
    }

    final rowCount = (itemCount + columns - 1) ~/ columns;
    return ListView.separated(
      physics: physics ?? const AlwaysScrollableScrollPhysics(),
      padding: padding,
      itemCount: rowCount,
      separatorBuilder: (_, _) => SizedBox(height: rowSpacing),
      itemBuilder: (context, rowIndex) {
        final start = rowIndex * columns;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int col = 0; col < columns; col++) ...[
              if (col > 0) SizedBox(width: columnSpacing),
              Expanded(
                child: (start + col) < itemCount
                    ? itemBuilder(context, start + col)
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        );
      },
    );
  }
}
