import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/murid_model.dart';

class MuridRuanganResponse {
  final String namaRuangan;
  final String? level;
  final String? waliRuangan;
  final List<MuridModel> murids;

  MuridRuanganResponse({
    required this.namaRuangan,
    this.level,
    this.waliRuangan,
    required this.murids,
  });
}

class MuridRepository {
  final ApiClient _client = ApiClient();

  Future<MuridRuanganResponse> getMuridRuangan({int? ruanganId}) async {
    try {
      final Map<String, dynamic> query = {};
      if (ruanganId != null && ruanganId > 0) {
        query['ruangan_id'] = ruanganId;
      }

      final response = await _client.dio.get(
        ApiConstants.muridRuangan,
        queryParameters: query,
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'] as Map<String, dynamic>? ?? {};
        final namaRuangan = data['ruangan']?.toString() ?? 'Ruangan';
        final level = data['level']?.toString();
        final waliRuangan = data['wali_ruangan']?.toString();
        final rawList = data['murids'] as List? ?? [];
        final list = rawList
            .whereType<Map>()
            .map((e) => MuridModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        return MuridRuanganResponse(
          namaRuangan: namaRuangan,
          level: level,
          waliRuangan: waliRuangan,
          murids: list,
        );
      } else {
        throw Exception(
          response.data['message'] ?? 'Gagal memuat daftar anggota ruangan.',
        );
      }
    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data['message'] != null) {
        throw Exception(e.response!.data['message']);
      }
      throw Exception('Gagal memuat anggota ruangan: ${e.message}');
    }
  }
}
