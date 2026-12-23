import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/dashboard_model.dart';

class DashboardRepository {
  final Dio _dio = ApiClient().dio;

  Future<DashboardDataModel?> getDashboard() async {
    try {
      final res = await _dio.get(ApiConstants.dashboard);
      if (res.statusCode == 200 && res.data['success'] == true) {
        return DashboardDataModel.fromJson(res.data['data']);
      }
    } catch (_) {}
    return null;
  }

  Future<List<Map<String, dynamic>>> getPengumuman() async {
    try {
      final res = await _dio.get(ApiConstants.pengumuman);
      if (res.statusCode == 200 && res.data['success'] == true) {
        final list = res.data['data'] as List<dynamic>? ?? [];
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (_) {}
    return [];
  }

  Future<List<Map<String, dynamic>>> getKalendar() async {
    try {
      final res = await _dio.get(ApiConstants.kalender);
      if (res.statusCode == 200 && res.data['success'] == true) {
        final list = res.data['data'] as List<dynamic>? ?? [];
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (_) {}
    return [];
  }
}
