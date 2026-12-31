import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/laporan_provider.dart';
import '../../providers/pembelian_provider.dart';
import '../../providers/pos_provider.dart';
import '../../providers/produk_provider.dart';
import '../../providers/stok_provider.dart';
import '../../providers/transaksi_provider.dart';
import '../../ui/auth/login_screen.dart';
import '../../ui/maintenance/maintenance_screen.dart';
import '../storage/storage_service.dart';

class SessionHelper {
  SessionHelper._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static bool _isHandlingSessionExpired = false;
  static bool _isHandlingMaintenance = false;

  static bool get isHandlingSessionExpired => _isHandlingSessionExpired;

  static void resetSessionExpiredFlag() {
    _isHandlingSessionExpired = false;
  }

  static void setMaintenanceScreenActive(bool active) {
    _isHandlingMaintenance = active;
  }

  static void resetMaintenanceFlag() {
    _isHandlingMaintenance = false;
  }

  static void resetAllProviders(BuildContext context) {
    try {
      context.read<AuthProvider>().reset();
    } catch (_) {}
    try {
      context.read<DashboardProvider>().reset();
    } catch (_) {}
    try {
      context.read<PosProvider>().reset();
    } catch (_) {}
    try {
      context.read<TransaksiProvider>().reset();
    } catch (_) {}
    try {
      context.read<ProdukProvider>().reset();
    } catch (_) {}
    try {
      context.read<StokProvider>().reset();
    } catch (_) {}
    try {
      context.read<PembelianProvider>().reset();
    } catch (_) {}
    try {
      context.read<LaporanProvider>().reset();
    } catch (_) {}
  }

  static Future<void> handleSessionExpired({String? message}) async {
    if (_isHandlingSessionExpired) return;
    _isHandlingSessionExpired = true;

    final token =
        StorageService.getCachedToken() ?? await StorageService.getToken();
    if (token == null || token.isEmpty) {
      _isHandlingSessionExpired = false;
      return;
    }

    await StorageService.clearAuth();

    final navState = navigatorKey.currentState;
    final ctx = navState?.context;
    if (ctx != null && ctx.mounted) {
      resetAllProviders(ctx);
    }

    navState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );

    if (message != null && message.isNotEmpty) {
      scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }

    Future.delayed(const Duration(seconds: 2), () {
      _isHandlingSessionExpired = false;
    });
  }

  static void handleMaintenanceMode({String? message}) {
    if (_isHandlingMaintenance) return;
    _isHandlingMaintenance = true;

    final navState = navigatorKey.currentState;
    navState?.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => MaintenanceScreen(message: message),
      ),
      (route) => false,
    );
  }
}
