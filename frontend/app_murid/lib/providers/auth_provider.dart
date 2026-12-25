import 'package:flutter/material.dart';
import '../core/storage/storage_service.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepo = AuthRepository();

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isMaintenance = false;
  String? _maintenanceMessage;

  UserModel? get user => _user;
  UserModel? get currentWali => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;
  bool get isMaintenance => _isMaintenance;
  String? get maintenanceMessage => _maintenanceMessage;

  Future<void> checkAuth() async {
    _isLoading = true;
    notifyListeners();
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        _user = null;
      } else {
        _user = await _authRepo.getCachedUser();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Login terpadu Username/Email + Kata Sandi
  Future<bool> login(String loginId, String password) async {
    _isLoading = true;
    _errorMessage = null;
    _isMaintenance = false;
    _maintenanceMessage = null;
    notifyListeners();

    try {
      final result = await _authRepo.login(loginId, password);
      _user = result.user;
      _isMaintenance = result.maintenance.isMaintenance;
      _maintenanceMessage = result.maintenance.message;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Aktivasi Mandiri Step 1: Verifikasi Identitas Keluarga
  Future<Map<String, dynamic>?> registerVerify({
    required String identifier,
    required String verificationValue,
    String? verificationType,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _authRepo.registerVerify(
        identifier: identifier,
        verificationValue: verificationValue,
        verificationType: verificationType,
      );
      _isLoading = false;
      notifyListeners();
      return data;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Aktivasi Mandiri Step 2: Kirim Kode OTP ke Email
  Future<Map<String, dynamic>?> registerSendOtp({
    required String registrationToken,
    required String email,
    String? username,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _authRepo.registerSendOtp(
        registrationToken: registrationToken,
        email: email,
        username: username,
      );
      _isLoading = false;
      notifyListeners();
      return data;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Aktivasi Mandiri Step 3: Verifikasi OTP Email, Selesaikan Pembuatan Akun & Auto-Login
  Future<bool> registerComplete({
    required String registrationToken,
    required String username,
    required String email,
    required String otpCode,
    String? noHp,
    required String password,
    required String passwordConfirmation,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _isMaintenance = false;
    _maintenanceMessage = null;
    notifyListeners();

    try {
      final result = await _authRepo.registerComplete(
        registrationToken: registrationToken,
        username: username,
        email: email,
        otpCode: otpCode,
        noHp: noHp,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      _user = result.user;
      _isMaintenance = result.maintenance.isMaintenance;
      _maintenanceMessage = result.maintenance.message;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> checkMaintenanceStatus() async {
    final status = await _authRepo.getMaintenanceStatus();
    _isMaintenance = status.isMaintenance;
    _maintenanceMessage = status.message;
    notifyListeners();
    return _isMaintenance;
  }

  void setMaintenanceMode(bool active, {String? message}) {
    _isMaintenance = active;
    if (message != null && message.trim().isNotEmpty) {
      _maintenanceMessage = message.trim();
    }
    notifyListeners();
  }

  Future<void> fetchProfile() async {
    _isLoading = true;
    notifyListeners();
    try {
      _user = await _authRepo.getProfile();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _authRepo.updatePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        newPasswordConfirmation: newPasswordConfirmation,
      );
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>?> forgotPassword(String loginId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _authRepo.forgotPassword(loginId);
      _isLoading = false;
      notifyListeners();
      return res;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<String?> verifyOtp({
    required String loginId,
    required String otpCode,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final resetToken = await _authRepo.verifyOtp(
        loginId: loginId,
        otpCode: otpCode,
      );
      _isLoading = false;
      notifyListeners();
      return resetToken;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> resetPassword({
    required String loginId,
    required String resetToken,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _authRepo.resetPassword(
        loginId: loginId,
        resetToken: resetToken,
        newPassword: newPassword,
        newPasswordConfirmation: newPasswordConfirmation,
      );
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateAccount({
    required String username,
    required String email,
    String? noHp,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _authRepo.updateAccount(
        username: username,
        email: email,
        noHp: noHp,
      );
      if (success && _user != null) {
        _user = _user!.copyWith(username: username, email: email, noHp: noHp);
        await StorageService.saveUser(_user!.toJson());
      }
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    await _authRepo.logout();
    _user = null;
    _isMaintenance = false;
    _maintenanceMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void reset() {
    _user = null;
    _isLoading = false;
    _errorMessage = null;
    _isMaintenance = false;
    _maintenanceMessage = null;
    notifyListeners();
  }
}
