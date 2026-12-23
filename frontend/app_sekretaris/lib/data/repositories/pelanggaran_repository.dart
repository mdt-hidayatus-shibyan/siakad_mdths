import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/pelanggaran_model.dart';

class PelanggaranRepository {
  final Dio _dio = ApiClient().dio;

  Future<LaporanPelanggaranModel> getLaporanPelanggaran({
    String? kategori,
    int? bulanHijriyahId,
  }) async {
    try {
      final params = <String, dynamic>{};
      if (kategori != null && kategori.isNotEmpty && kategori != 'Semua') {
        params['kategori'] = kategori;
      }
      if (bulanHijriyahId != null) {
        params['bulan_hijriyah_id'] = bulanHijriyahId;
      }

      final response = await _dio.get(
        ApiConstants.laporanPelanggaranMurid,
        queryParameters: params,
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return LaporanPelanggaranModel.fromJson(
          response.data['data'] as Map<String, dynamic>,
        );
      }

      throw Exception(
        response.data['message'] ?? 'Gagal memuat laporan pelanggaran murid.',
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        throw Exception('${data['message']}');
      }
      throw Exception('Gagal memuat laporan pelanggaran: ${e.message}');
    }
  }
}
