import 'package:flutter/material.dart';

enum BadgeTone { success, info, warning, danger, neutral }

class StatusBadgeChip extends StatelessWidget {
  final String label;
  final BadgeTone tone;
  final IconData? icon;
  final double fontSize;

  const StatusBadgeChip({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
    this.fontSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    late Color fg;
    late Color bg;

    switch (tone) {
      case BadgeTone.success:
        fg = isDark ? const Color(0xFF4ADE80) : const Color(0xFF0B6623);
        bg = isDark ? const Color(0xFF0F3818) : const Color(0xFFD1F4DB);
        break;
      case BadgeTone.info:
        fg = isDark ? const Color(0xFF60A5FA) : const Color(0xFF1E40AF);
        bg = isDark ? const Color(0xFF172554) : const Color(0xFFDBEAFE);
        break;
      case BadgeTone.warning:
        fg = isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
        bg = isDark ? const Color(0xFF422006) : const Color(0xFFFEF3C7);
        break;
      case BadgeTone.danger:
        fg = isDark ? const Color(0xFFF87171) : const Color(0xFFB91C1C);
        bg = isDark ? const Color(0xFF450A0A) : const Color(0xFFFEE2E2);
        break;
      case BadgeTone.neutral:
        fg = Theme.of(context).colorScheme.onSurfaceVariant;
        bg = Theme.of(context).colorScheme.surfaceContainerHighest;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
