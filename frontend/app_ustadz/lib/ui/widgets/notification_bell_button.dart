import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:mdt_hidayatus_shibyan_mobile/ui/widgets/app_icon.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/haptic_helper.dart';
import '../../core/utils/responsive_layout.dart';
import '../../data/models/panitia_ikhtibar_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/panitia_ikhtibar_provider.dart';
import '../tabs/panitia_ikhtibar/evaluasi_ikhtibar_screen.dart';

/// Tombol ikon notifikasi Evaluasi Ikhtibar untuk AppBar dan Header Beranda.
class NotificationBellButton extends StatelessWidget {
  final double size;

  const NotificationBellButton({super.key, this.size = 34});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark
        ? AppColors.primaryDark
        : AppColors.primaryLight;

    return Consumer<PanitiaIkhtibarProvider>(
      builder: (context, provider, _) {
        final unreadCount = provider.unreadEvaluasiCount;
        final hasUnread = unreadCount > 0;
        final accentColor = hasUnread ? AppColors.amberAccent : primaryColor;

        return Tooltip(
          message: hasUnread
              ? '$unreadCount notifikasi Evaluasi Ikhtibar baru'
              : 'Notifikasi Evaluasi Ikhtibar',
          child: M3ScaleOnPress(
            onTap: () {
              HapticHelper.light();
              EvaluasiNotificationSheet.show(context);
            },
            pressedScale: 0.90,
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: isDark ? 0.18 : 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: hasUnread
                        ? Border.all(
                            color: accentColor.withValues(
                              alpha: isDark ? 0.45 : 0.35,
                            ),
                            width: 1.0,
                          )
                        : null,
                  ),
                  child: Center(
                    child: AppIcon(
                      icon: hasUnread
                          ? HugeIcons.strokeRoundedNotification02
                          : HugeIcons.strokeRoundedNotification01,
                      size: size >= 38 ? 20 : 18,
                      color: accentColor,
                    ),
                  ),
                ),
                if (hasUnread)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 17,
                        minHeight: 17,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4.5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.roseDanger,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          width: 1.4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.roseDanger.withValues(alpha: 0.4),
                            blurRadius: 5,
                            offset: const Offset(0, 1.5),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        unreadCount > 99 ? '99+' : '$unreadCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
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
}

/// BottomSheet daftar notifikasi Evaluasi Ikhtibar dari pengguna lain.
class EvaluasiNotificationSheet extends StatelessWidget {
  final BuildContext hostContext;

  const EvaluasiNotificationSheet({super.key, required this.hostContext});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EvaluasiNotificationSheet(hostContext: context),
    );
  }

  Future<void> _handleMarkAllRead(BuildContext context) async {
    final user = context.read<AuthProvider>().user;
    if (user == null || user.id <= 0) return;
    HapticHelper.medium();
    await context.read<PanitiaIkhtibarProvider>().markEvaluasiAsRead(
      userId: user.id,
    );
  }

  void _openEvaluasiScreen(BuildContext context, {String? tahap}) {
    Navigator.pop(context);
    if (!hostContext.mounted) return;
    ResponsiveLayout.openSecondaryPage(
      hostContext,
      builder: (_) => EvaluasiIkhtibarScreen(initialTahap: tahap),
    );
  }

  Color _tahapColor(String tahap, Color primaryColor) {
    switch (tahap) {
      case 'pra_acara':
        return AppColors.skyBlueAccent;
      case 'saat_acara':
        return AppColors.amberAccent;
      case 'pasca_acara':
        return primaryColor;
      default:
        return primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark
        ? AppColors.primaryDark
        : AppColors.primaryLight;
    final maxListHeight = MediaQuery.of(context).size.height * 0.46;

    return Consumer<PanitiaIkhtibarProvider>(
      builder: (context, provider, _) {
        final unreadCount = provider.unreadEvaluasiCount;
        final items = provider.latestNotifItems;

        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF161D16) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
              color: isDark ? AppColors.outlineDark : const Color(0xFFE2E8F0),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            20 + MediaQuery.of(context).padding.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle Bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.black12,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color:
                              (unreadCount > 0
                                      ? AppColors.amberAccent
                                      : primaryColor)
                                  .withValues(alpha: isDark ? 0.20 : 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: AppIcon(
                          icon: unreadCount > 0
                              ? HugeIcons.strokeRoundedNotification02
                              : HugeIcons.strokeRoundedNotification01,
                          size: 20,
                          color: unreadCount > 0
                              ? AppColors.amberAccent
                              : primaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Notifikasi',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            unreadCount > 0
                                ? '$unreadCount Evaluasi Ikhtibar baru'
                                : 'Kepanitiaan & Evaluasi Ikhtibar',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: unreadCount > 0
                                  ? AppColors.amberAccent
                                  : (isDark ? Colors.white60 : Colors.black54),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (unreadCount > 0)
                        TextButton(
                          onPressed: () => _handleMarkAllRead(context),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'Tandai Dibaca',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ),
                      IconButton(
                        icon: const AppIcon(icon: HugeIcons.strokeRoundedCancel01, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Daftar Notifikasi atau Empty State
              if (unreadCount > 0 && items.isNotEmpty)
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxListHeight),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) => _buildNotifCard(
                      context: context,
                      item: items[index],
                      isDark: isDark,
                      primaryColor: primaryColor,
                    ),
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 24,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1F291F)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isDark
                          ? AppColors.outlineDark
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Column(
                    children: [
                      AppIcon(
                        icon: HugeIcons.strokeRoundedNotificationSnooze01,
                        size: 36,
                        color: isDark ? Colors.white38 : Colors.black26,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Belum ada notifikasi baru',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Notifikasi akan muncul saat ada catatan Evaluasi Ikhtibar baru dari pengguna lain.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.4,
                          color: isDark ? Colors.white60 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              // Tombol Aksi
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    HapticHelper.light();
                    _openEvaluasiScreen(
                      context,
                      tahap: items.isNotEmpty ? items.first.tahap : null,
                    );
                  },
                  icon: const AppIcon(icon: HugeIcons.strokeRoundedComment02, size: 17),
                  label: const Text(
                    'Buka Evaluasi',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNotifCard({
    required BuildContext context,
    required EvaluasiNotifikasiItem item,
    required bool isDark,
    required Color primaryColor,
  }) {
    final stageColor = _tahapColor(item.tahap, primaryColor);

    return Material(
      color: isDark ? const Color(0xFF1F291F) : const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          HapticHelper.light();
          _openEvaluasiScreen(context, tahap: item.tahap);
        },
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.roseDanger.withValues(alpha: 0.30),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.roseDanger,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'BARU',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: stageColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item.tahapLabel,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: stageColor,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    item.tanggalEvaluasiLabel,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isDark ? Colors.white54 : Colors.black45,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                item.judul,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                '${item.penginputNama} • ${item.pengisiRingkas}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: primaryColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (item.catatanRingkas.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  item.catatanRingkas,
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.35,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
