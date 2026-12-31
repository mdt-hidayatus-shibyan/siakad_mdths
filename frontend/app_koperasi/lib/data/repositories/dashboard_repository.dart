import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/dashboard_koperasi_model.dart';

class DashboardRepository {
  final ApiClient _client = ApiClient();

  Future<DashboardKoperasiModel> getDashboard() async {
    try {
      final response = await _client.dio.get(ApiConstants.koperasiDashboard);
      if (response.statusCode == 200 && response.data['success'] == true) {
        return DashboardKoperasiModel.fromJson(
          Map<String, dynamic>.from(response.data['data']),
        );
      }
      throw Exception(
        response.data['message'] ?? 'Gagal memuat dashboard koperasi.',
      );
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }
}
