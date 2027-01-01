import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

/// Wrapper untuk [HugeIcon] agar ukuran ikon selalu presisi dan terpusat
/// meskipun berada di dalam parent dengan batas minimum ketat seperti
/// [InputDecoration.prefixIcon], [InputDecoration.suffixIcon], [ListTile],
/// maupun [Container] berukuran tetap.
class AppIcon extends StatelessWidget {
  final List<List<dynamic>> icon;
  final Color? color;
  final Color? secondaryColor;
  final bool disableSecondaryOpacity;
  final double? size;
  final double? strokeWidth;
  final bool matchTextDirection;

  const AppIcon({
    super.key,
    required this.icon,
    this.color,
    this.secondaryColor,
    this.disableSecondaryOpacity = false,
    this.size,
    this.strokeWidth,
    this.matchTextDirection = false,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: HugeIcon(
        icon: icon,
        color: color,
        secondaryColor: secondaryColor,
        disableSecondaryOpacity: disableSecondaryOpacity,
        size: size,
        strokeWidth: strokeWidth,
        matchTextDirection: matchTextDirection,
      ),
    );
  }
}
