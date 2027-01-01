import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:mdt_hidayatus_shibyan_mobile/ui/widgets/app_icon.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/haptic_helper.dart';
import '../../core/utils/session_helper.dart';
import '../../data/repositories/auth_repository.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';
import '../navigation/main_navigation_shell.dart';
import '../widgets/glass_card.dart';

class MaintenanceScreen extends StatefulWidget {
  final String? message;

  const MaintenanceScreen({super.key, this.message});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  bool _isChecking = false;
  late String _displayMessage;

  @override
  void initState() {
    super.initState();
    SessionHelper.setMaintenanceScreenActive(true);
    final initialMsg = widget.message?.trim();
    _displayMessage = (initialMsg != null && initialMsg.isNotEmpty)
        ? initialMsg
        : MaintenanceStatus.defaultMessage;
  }

  @override
  void dispose() {
    SessionHelper.setMaintenanceScreenActive(false);
    super.dispose();
  }

  Future<void> _handleCheckStatus() async {
    if (_isChecking) return;
    HapticHelper.medium();
    setState(() => _isChecking = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final isStillMaintenance = await authProvider.checkMaintenanceStatus();
      if (!mounted) return;

      if (!isStillMaintenance) {
        HapticHelper.confirmSuccess();
        SessionHelper.resetMaintenanceFlag();

        if (authProvider.isAuthenticated) {
          Navigator.pushAndRemoveUntil(
            context,
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => const MainNavigationShell(),
              transitionsBuilder: (_, a, __, c) =>
                  FadeTransition(opacity: a, child: c),
            ),
            (route) => false,
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => const LoginScreen(),
              transitionsBuilder: (_, a, __, c) =>
                  FadeTransition(opacity: a, child: c),
            ),
            (route) => false,
          );
        }
      } else {
        HapticHelper.warning();
        final updatedMsg = authProvider.maintenanceMessage?.trim();
        if (updatedMsg != null && updatedMsg.isNotEmpty) {
          setState(() => _displayMessage = updatedMsg);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                AppIcon(icon: HugeIcons.strokeRoundedWrench01, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Aplikasi masih dalam perbaikan. Silakan coba lagi nanti.',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.amberAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isChecking = false);
      }
    }
  }

  Future<void> _handleLogout() async {
    HapticHelper.medium();
    final authProvider = context.read<AuthProvider>();
    await authProvider.logout();
    if (!mounted) return;

    SessionHelper.resetMaintenanceFlag();
    SessionHelper.resetSessionExpiredFlag();
    SessionHelper.resetAllProviders(context);

    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const LoginScreen(),
        transitionsBuilder: (_, a, __, c) =>
            FadeTransition(opacity: a, child: c),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final user = context.watch<AuthProvider>().user;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  M3StaggeredFadeSlide(
                    index: 0,
                    child: Column(
                      children: [
                        // Maintenance Emblem
                        Container(
                          width: 108,
                          height: 108,
                          decoration: BoxDecoration(
                            color: AppColors.amberAccent.withValues(
                              alpha: isDark ? 0.16 : 0.12,
                            ),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: AppColors.amberAccent.withValues(
                                alpha: isDark ? 0.35 : 0.30,
                              ),
                              width: 1.5,
                            ),
                          ),
                          child: AppIcon(
                            icon: HugeIcons.strokeRoundedTools,
                            size: 54,
                            color: isDark
                                ? const Color(0xFFFBBF24)
                                : const Color(0xFFD97706),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Status Pill Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.amberAccent.withValues(
                              alpha: isDark ? 0.18 : 0.14,
                            ),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.amberAccent.withValues(
                                alpha: 0.35,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppIcon(
                                icon: HugeIcons.strokeRoundedWrench01,
                                size: 14,
                                color: isDark
                                    ? const Color(0xFFFBBF24)
                                    : const Color(0xFFB45309),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'PEMELIHARAAN SISTEM',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: isDark
                                      ? const Color(0xFFFBBF24)
                                      : const Color(0xFFB45309),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        Text(
                          'Aplikasi Dalam Perbaikan',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            color: isDark
                                ? const Color(0xFFE2E3DD)
                                : const Color(0xFF191C19),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Ustadz - MDTHS untuk sementara tidak dapat digunakan.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Keterangan Card
                  M3StaggeredFadeSlide(
                    index: 1,
                    child: GlassCard(
                      padding: const EdgeInsets.all(20),
                      borderRadius: 24,
                      enablePressAnimation: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              AppIcon(
                                icon: HugeIcons.strokeRoundedInformationCircle,
                                size: 18,
                                color: isDark
                                    ? const Color(0xFFFBBF24)
                                    : const Color(0xFFD97706),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Keterangan Perbaikan',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.3,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _displayMessage,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.55,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? const Color(0xFFE2E3DD)
                                  : const Color(0xFF1F2421),
                            ),
                          ),
                          if (user != null) ...[
                            const SizedBox(height: 16),
                            Divider(
                              height: 1,
                              color: colorScheme.outlineVariant.withValues(
                                alpha: 0.4,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                AppIcon(
                                  icon: HugeIcons.strokeRoundedUser,
                                  size: 16,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Masuk sebagai: ${user.name}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Action Buttons
                  M3StaggeredFadeSlide(
                    index: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: 52,
                          child: M3ScaleOnPress(
                            onTap: _isChecking ? null : _handleCheckStatus,
                            pressedScale: 0.96,
                            borderRadius: BorderRadius.circular(16),
                            child: FilledButton.icon(
                              onPressed: _isChecking
                                  ? null
                                  : _handleCheckStatus,
                              style: FilledButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: _isChecking
                                  ? SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: isDark
                                            ? AppColors.onPrimaryDark
                                            : Colors.white,
                                      ),
                                    )
                                  : const AppIcon(icon: HugeIcons.strokeRoundedRefresh, size: 20),
                              label: Text(
                                _isChecking
                                    ? 'Memeriksa Status...'
                                    : 'Cek Status Perbaikan',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: _isChecking ? null : _handleLogout,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.roseDanger,
                              side: BorderSide(
                                color: AppColors.roseDanger.withValues(
                                  alpha: 0.4,
                                ),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: const AppIcon(icon: HugeIcons.strokeRoundedLogout01, size: 18),
                            label: const Text(
                              'Keluar Akun',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
