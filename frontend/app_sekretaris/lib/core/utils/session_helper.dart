import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/akademik_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/bantuan_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/kas_provider.dart';
import '../../providers/murid_provider.dart';
import '../../providers/pelanggaran_provider.dart';
import '../../providers/presensi_provider.dart';
import '../../providers/tagihan_provider.dart';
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
      context.read<MuridProvider>().reset();
    } catch (_) {}
    try {
      context.read<PelanggaranProvider>().reset();
    } catch (_) {}
    try {
      context.read<PresensiProvider>().reset();
    } catch (_) {}
    try {
      context.read<KasProvider>().reset();
    } catch (_) {}
    try {
      context.read<TagihanProvider>().reset();
    } catch (_) {}
    try {
      context.read<AkademikProvider>().reset();
    } catch (_) {}
    try {
      context.read<BantuanProvider>().reset();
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

    try {
      await StorageService.clearAuth();

      final expiredMessage =
          message ??
          'Masa berlaku sesi login Anda telah berakhir demi keamanan. Silakan masuk kembali ke akun Sekretaris Anda.';

      void redirectToLogin() {
        final navState = navigatorKey.currentState;
        final ctx = navigatorKey.currentContext;
        if (ctx != null) {
          resetAllProviders(ctx);
        }
        if (navState != null) {
          navState.pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) =>
                  LoginScreen(sessionExpiredMessage: expiredMessage),
            ),
            (route) => false,
          );
        } else {
          Future.delayed(
            const Duration(milliseconds: 250),
            redirectToLogin,
          );
        }
      }

      redirectToLogin();
    } finally {
      Future.delayed(const Duration(seconds: 2), () {
        _isHandlingSessionExpired = false;
      });
    }
  }

  static void handleMaintenanceMode({String? message}) {
    if (_isHandlingMaintenance) return;
    _isHandlingMaintenance = true;

    final maintenanceMsg = (message != null && message.trim().isNotEmpty)
        ? message.trim()
        : 'Aplikasi sedang dalam perbaikan dan pemeliharaan sistem. Mohon tunggu beberapa saat hingga perbaikan selesai.';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currentContext = navigatorKey.currentContext;
      if (currentContext != null) {
        try {
          currentContext.read<AuthProvider>().setMaintenanceMode(
            true,
            message: maintenanceMsg,
          );
        } catch (_) {}
      }

      final navState = navigatorKey.currentState;
      if (navState != null) {
        navState.pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => MaintenanceScreen(message: maintenanceMsg),
          ),
          (route) => false,
        );
      } else {
        _isHandlingMaintenance = false;
      }
    });
  }
}
