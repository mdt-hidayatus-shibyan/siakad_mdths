import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/storage_service.dart';
import '../models/user_model.dart';

class MaintenanceStatus {
  final bool isMaintenance;
  final String message;

  const MaintenanceStatus({
    required this.isMaintenance,
    required this.message,
  });

  static const String defaultMessage =
      'Aplikasi sedang dalam perbaikan dan pemeliharaan sistem. Mohon tunggu beberapa saat hingga perbaikan selesai.';

  factory MaintenanceStatus.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const MaintenanceStatus(
        isMaintenance: false,
        message: defaultMessage,
      );
    }
    final rawFlag = json['is_maintenance'];
    final isMaint = rawFlag == true || rawFlag == 1 || rawFlag == '1';
    final rawMsg = json['message']?.toString().trim();
    return MaintenanceStatus(
      isMaintenance: isMaint,
      message: (rawMsg != null && rawMsg.isNotEmpty) ? rawMsg : defaultMessage,
    );
  }
}

class LoginResult {
  final UserModel user;
  final MaintenanceStatus maintenance;

  const LoginResult({required this.user, required this.maintenance});
}

class AuthRepository {
  final ApiClient _client = ApiClient();

  Future<LoginResult> login(String loginId, String password) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.login,
        data: {
          'login_id': loginId,
          'password': password,
          'app_source': ApiConstants.appSource,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final token = response.data['token']?.toString() ?? '';
        final userJson = Map<String, dynamic>.from(response.data['user']);
        final user = UserModel.fromJson(userJson);

        if (!user.isPetugasKoperasi) {
          throw Exception(
            'Akses Ditolak! Hanya akun dengan role petugas-koperasi atau administrator yang dapat masuk ke aplikasi ini.',
          );
        }

        await StorageService.saveToken(token);
        await StorageService.saveUser(userJson);

        final maintenanceJson = response.data['maintenance'] is Map
            ? Map<String, dynamic>.from(response.data['maintenance'])
            : null;

        return LoginResult(
          user: user,
          maintenance: MaintenanceStatus.fromJson(maintenanceJson),
        );
      } else {
        throw Exception(response.data['message'] ?? 'Login gagal.');
      }
    } on DioException catch (e) {
      throw Exception(
        ApiClient.extractErrorMessage(
          e,
          fallback:
              'Gagal terhubung ke server API. Periksa URL server dan koneksi internet.',
        ),
      );
    }
  }

  Future<MaintenanceStatus> getMaintenanceStatus() async {
    try {
      final response = await _client.dio.get(
        ApiConstants.appStatus,
        options: Options(
          sendTimeout: const Duration(seconds: 6),
          receiveTimeout: const Duration(seconds: 6),
        ),
      );
      if (response.statusCode == 200 && response.data is Map) {
        final data = response.data['data'];
        if (data is Map) {
          return MaintenanceStatus.fromJson(Map<String, dynamic>.from(data));
        }
      }
      return const MaintenanceStatus(
        isMaintenance: false,
        message: MaintenanceStatus.defaultMessage,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 503 && e.response?.data is Map) {
        final msg = e.response?.data['message']?.toString().trim();
        return MaintenanceStatus(
          isMaintenance: true,
          message: (msg != null && msg.isNotEmpty)
              ? msg
              : MaintenanceStatus.defaultMessage,
        );
      }
      return const MaintenanceStatus(
        isMaintenance: false,
        message: MaintenanceStatus.defaultMessage,
      );
    } catch (_) {
      return const MaintenanceStatus(
        isMaintenance: false,
        message: MaintenanceStatus.defaultMessage,
      );
    }
  }

  Future<UserModel> getProfile() async {
    try {
      final response = await _client.dio.get(ApiConstants.profile);
      if (response.statusCode == 200 && response.data['success'] == true) {
        final userJson = Map<String, dynamic>.from(response.data['user']);
        await StorageService.saveUser(userJson);
        return UserModel.fromJson(userJson);
      }
      throw Exception(response.data['message'] ?? 'Gagal memuat profil.');
    } on DioException catch (e) {
      final cached = await getCachedUser();
      if (cached != null && e.response == null) return cached;
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<bool> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.updatePassword,
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
          'new_password_confirmation': newPasswordConfirmation,
        },
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        return true;
      }
      throw Exception(
        response.data['message'] ?? 'Gagal memperbarui kata sandi.',
      );
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<bool> updateAccount({
    required String username,
    required String email,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.updateAccount,
        data: {'username': username, 'email': email},
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        return true;
      }
      throw Exception(response.data['message'] ?? 'Gagal memperbarui akun.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<Map<String, dynamic>> forgotPassword(String loginId) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.forgotPassword,
        data: {'login_id': loginId},
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        return {
          'message': response.data['message'] ??
              'Kode OTP telah dikirim ke email Anda.',
          'email_masked': response.data['data']?['email_masked'] ?? '',
        };
      }
      throw Exception(
        response.data['message'] ?? 'Gagal mengirim kode pemulihan.',
      );
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<String> verifyOtp({
    required String loginId,
    required String otpCode,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.verifyOtp,
        data: {'login_id': loginId, 'otp_code': otpCode},
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['data']?['reset_token']?.toString() ?? '';
      }
      throw Exception(response.data['message'] ?? 'Kode OTP tidak valid.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<bool> resetPassword({
    required String loginId,
    required String resetToken,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.resetPassword,
        data: {
          'login_id': loginId,
          'reset_token': resetToken,
          'password': newPassword,
          'password_confirmation': newPasswordConfirmation,
        },
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        return true;
      }
      throw Exception(
        response.data['message'] ?? 'Gagal mengatur ulang kata sandi.',
      );
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<void> logout() async {
    try {
      await _client.dio.post(ApiConstants.logout);
    } catch (_) {}
    await StorageService.clearAuth();
  }

  Future<UserModel?> getCachedUser() async {
    final userMap = await StorageService.getUser();
    if (userMap != null) {
      return UserModel.fromJson(userMap);
    }
    return null;
  }
}
