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

  String _extractDioError(DioException e, String fallback) {
    if (e.response?.data is Map) {
      final data = e.response!.data as Map;
      if (data['errors'] is Map && (data['errors'] as Map).isNotEmpty) {
        final firstVal = (data['errors'] as Map).values.first;
        if (firstVal is List && firstVal.isNotEmpty) {
          return firstVal.first.toString();
        }
      }
      if (data['message'] != null && data['message'].toString().isNotEmpty) {
        return data['message'].toString();
      }
    }
    return fallback;
  }

  /// Login terpadu Username/Email + Kata Sandi (POST /api/login)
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
        final token = response.data['token'].toString();
        final userJson = Map<String, dynamic>.from(response.data['user']);
        await StorageService.saveToken(token);
        await StorageService.saveUser(userJson);

        final maintenanceJson = response.data['maintenance'] is Map
            ? Map<String, dynamic>.from(response.data['maintenance'])
            : null;

        return LoginResult(
          user: UserModel.fromJson(userJson),
          maintenance: MaintenanceStatus.fromJson(maintenanceJson),
        );
      } else {
        throw Exception(response.data['message'] ?? 'Login gagal.');
      }
    } on DioException catch (e) {
      throw Exception(
        _extractDioError(
          e,
          'Gagal terhubung ke server. Periksa koneksi internet atau URL server API.',
        ),
      );
    }
  }

  /// Aktivasi Mandiri Step 1: Verifikasi Identitas Keluarga (No. Reg/KK/NISM + Faktor Keamanan)
  Future<Map<String, dynamic>> registerVerify({
    required String identifier,
    required String verificationValue,
    String? verificationType,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.waliRegisterVerify,
        data: {
          'identifier': identifier,
          'verification_value': verificationValue,
          if (verificationType != null) 'verification_type': verificationType,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data['data'] ?? {});
      }
      throw Exception(
        response.data['message'] ?? 'Verifikasi identitas keluarga gagal.',
      );
    } on DioException catch (e) {
      throw Exception(
        _extractDioError(e, 'Gagal memverifikasi identitas keluarga.'),
      );
    }
  }

  /// Aktivasi Mandiri Step 2: Kirim Kode OTP 6-Digit ke Email Wali Murid
  Future<Map<String, dynamic>> registerSendOtp({
    required String registrationToken,
    required String email,
    String? username,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.waliRegisterSendOtp,
        data: {
          'registration_token': registrationToken,
          'email': email.trim(),
          if (username != null && username.trim().isNotEmpty)
            'username': username.trim(),
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'] is Map
            ? Map<String, dynamic>.from(response.data['data'])
            : <String, dynamic>{};
        return {
          ...data,
          'message':
              response.data['message']?.toString() ??
              'Kode OTP telah dikirim ke email Anda.',
        };
      }
      throw Exception(
        response.data['message'] ?? 'Gagal mengirimkan kode OTP ke email.',
      );
    } on DioException catch (e) {
      throw Exception(
        _extractDioError(e, 'Gagal mengirimkan kode OTP ke email.'),
      );
    }
  }

  /// Aktivasi Mandiri Step 3: Verifikasi OTP Email, Simpan Kredensial & Auto-Login
  Future<LoginResult> registerComplete({
    required String registrationToken,
    required String username,
    required String email,
    required String otpCode,
    String? noHp,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.waliRegisterComplete,
        data: {
          'registration_token': registrationToken,
          'username': username,
          'email': email,
          'otp_code': otpCode.trim(),
          if (noHp != null && noHp.trim().isNotEmpty) 'no_hp': noHp.trim(),
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          response.data['success'] == true) {
        final token = response.data['token'].toString();
        final userJson = Map<String, dynamic>.from(response.data['user']);
        await StorageService.saveToken(token);
        await StorageService.saveUser(userJson);

        final maintenanceJson = response.data['maintenance'] is Map
            ? Map<String, dynamic>.from(response.data['maintenance'])
            : null;

        return LoginResult(
          user: UserModel.fromJson(userJson),
          maintenance: MaintenanceStatus.fromJson(maintenanceJson),
        );
      }
      throw Exception(
        response.data['message'] ?? 'Aktivasi akun Wali Murid gagal.',
      );
    } on DioException catch (e) {
      throw Exception(
        _extractDioError(e, 'Gagal menyelesaikan aktivasi akun Wali Murid.'),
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
      } else {
        throw Exception(response.data['message'] ?? 'Gagal memuat profil.');
      }
    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data['message'] != null) {
        throw Exception(e.response!.data['message']);
      }
      final cached = await getCachedUser();
      if (cached != null) return cached;
      throw Exception('Gagal terhubung ke server: ${e.message}');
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
      } else {
        throw Exception(
          response.data['message'] ?? 'Gagal memperbarui kata sandi.',
        );
      }
    } on DioException catch (e) {
      throw Exception(
        _extractDioError(e, 'Gagal memperbarui kata sandi: ${e.message}'),
      );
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
          'message':
              response.data['message'] ??
              'Kode OTP telah dikirim ke email Anda.',
          'email_masked': response.data['data']?['email_masked'] ?? '',
        };
      } else {
        throw Exception(
          response.data['message'] ??
              'Gagal memproses permintaan reset kata sandi.',
        );
      }
    } on DioException catch (e) {
      throw Exception(
        _extractDioError(e, 'Gagal mengirim kode pemulihan: ${e.message}'),
      );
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
        return response.data['data']?['reset_token'] ?? '';
      } else {
        throw Exception(response.data['message'] ?? 'Kode OTP tidak valid.');
      }
    } on DioException catch (e) {
      throw Exception(
        _extractDioError(e, 'Gagal memverifikasi kode OTP: ${e.message}'),
      );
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
      } else {
        throw Exception(
          response.data['message'] ?? 'Gagal mengatur ulang kata sandi.',
        );
      }
    } on DioException catch (e) {
      throw Exception(
        _extractDioError(e, 'Gagal mengatur ulang kata sandi: ${e.message}'),
      );
    }
  }

  Future<bool> updateAccount({
    required String username,
    required String email,
    String? noHp,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.updateAccount,
        data: {
          'username': username,
          'email': email,
          if (noHp != null) 'no_hp': noHp,
        },
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        return true;
      } else {
        throw Exception(response.data['message'] ?? 'Gagal memperbarui akun.');
      }
    } on DioException catch (e) {
      throw Exception(
        _extractDioError(e, 'Gagal memperbarui akun: ${e.message}'),
      );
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
