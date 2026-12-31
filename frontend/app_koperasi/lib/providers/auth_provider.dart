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
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;
  bool get isMaintenance => _isMaintenance;
  String? get maintenanceMessage => _maintenanceMessage;

  void reset() {
    _user = null;
    _isLoading = false;
    _errorMessage = null;
    _isMaintenance = false;
    _maintenanceMessage = null;
    notifyListeners();
  }

  Future<void> checkAuth() async {
    _isLoading = true;
    notifyListeners();
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        _user = null;
      } else {
        final cached = await _authRepo.getCachedUser();
        if (cached != null && cached.isPetugasKoperasi) {
          _user = cached;
        } else {
          await StorageService.clearAuth();
          _user = null;
        }
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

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
      final ok = await _authRepo.updatePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        newPasswordConfirmation: newPasswordConfirmation,
      );
      _isLoading = false;
      notifyListeners();
      return ok;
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
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final ok = await _authRepo.updateAccount(
        username: username,
        email: email,
      );
      if (ok) {
        await fetchProfile();
      }
      _isLoading = false;
      notifyListeners();
      return ok;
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
      final token = await _authRepo.verifyOtp(
        loginId: loginId,
        otpCode: otpCode,
      );
      _isLoading = false;
      notifyListeners();
      return token;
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
      final ok = await _authRepo.resetPassword(
        loginId: loginId,
        resetToken: resetToken,
        newPassword: newPassword,
        newPasswordConfirmation: newPasswordConfirmation,
      );
      _isLoading = false;
      notifyListeners();
      return ok;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authRepo.logout();
    reset();
  }
}
