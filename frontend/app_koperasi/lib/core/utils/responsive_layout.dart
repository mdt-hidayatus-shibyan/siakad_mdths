import 'package:flutter/material.dart';

/// Adaptive layout breakpoints based on available window/parent width.
class ResponsiveBreakpoints {
  ResponsiveBreakpoints._();

  /// Tablet portrait / foldable unfolded / split-screen threshold.
  static const double tablet = 600.0;

  /// Split-pane POS Kasir (katalog kiri + keranjang live kanan) threshold.
  static const double posSplit = 820.0;

  /// Wide tablet landscape / master-detail threshold.
  static const double wideTablet = 900.0;

  /// Extended NavigationRail threshold.
  static const double extendedRail = 1100.0;
}

class ResponsiveLayout {
  ResponsiveLayout._();

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= ResponsiveBreakpoints.tablet;

  static bool isWideTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= ResponsiveBreakpoints.wideTablet;

  static double horizontalPadding(double maxWidth) {
    if (maxWidth >= ResponsiveBreakpoints.wideTablet) return 24.0;
    if (maxWidth >= ResponsiveBreakpoints.tablet) return 20.0;
    return 16.0;
  }

  static int gridColumns(
    double maxWidth, {
    double minCardWidth = 320.0,
    int maxColumns = 3,
  }) {
    if (maxWidth < 680) return 1;
    final calculated = (maxWidth / minCardWidth).floor();
    return calculated.clamp(2, maxColumns);
  }
}

/// Constrains and centers content on tablet/wide screens while staying full-width on phones.
class ResponsiveCenter extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = 1120.0,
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

/// Lazy multi-column list builder that supports variable-height cards without overflow.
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
    this.padding = const EdgeInsets.fromLTRB(16, 4, 16, 24),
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
