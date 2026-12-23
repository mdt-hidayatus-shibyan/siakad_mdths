import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/jadwal_model.dart';
import 'glass_card.dart';

class ScheduleCard extends StatelessWidget {
  final JadwalItemModel item;
  final String? ruangan;
  final VoidCallback? onTap;

  const ScheduleCard({
    super.key,
    required this.item,
    this.ruangan,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;

    return GlassCard(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.primaryContainerDark.withValues(alpha: 0.3)
                        : AppColors.primaryContainerLight.withValues(
                            alpha: 0.6,
                          ),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: primaryColor.withValues(alpha: 0.28),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 11.5,
                        color: primaryColor,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          item.jamKe != null && item.jamKe!.isNotEmpty
                              ? 'Jam Ke-${item.jamKe} • ${item.waktu}'
                              : item.waktu,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (item.isUjian) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.violetAccent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: AppColors.violetAccent.withValues(alpha: 0.35),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.assignment_turned_in_rounded,
                        size: 11,
                        color: AppColors.violetAccent,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Ujian',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? const Color(0xFFA78BFA)
                              : AppColors.violetAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.mapel,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                Icons.person_rounded,
                size: 13,
                color: isDark
                    ? const Color(0xFF8D9387)
                    : const Color(0xFF73796E),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  item.isUjian
                      ? 'Pengawas: ${item.ustadz}'
                      : 'Ustadz: ${item.ustadz}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? const Color(0xFF8D9387)
                        : const Color(0xFF73796E),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (ruangan != null && ruangan!.isNotEmpty) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.meeting_room_rounded,
                  size: 13,
                  color: isDark
                      ? const Color(0xFF8D9387)
                      : const Color(0xFF73796E),
                ),
                const SizedBox(width: 3),
                Text(
                  ruangan!,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? const Color(0xFF8D9387)
                        : const Color(0xFF73796E),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
