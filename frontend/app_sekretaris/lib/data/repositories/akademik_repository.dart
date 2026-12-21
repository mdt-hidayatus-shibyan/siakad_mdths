import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/akademik_model.dart';

class AkademikRepository {
  final ApiClient _client = ApiClient();

  Future<KalendarPendidikanResponse> getKalendar({int? tahunId}) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.kalender,
        queryParameters: {if (tahunId != null) 'tahun_id': tahunId},
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return KalendarPendidikanResponse.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Gagal memuat kalender');
      }
    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data['message'] != null) {
        throw Exception(e.response!.data['message']);
      }
      throw Exception('Gagal memuat kalender pendidikan: ${e.message}');
    }
  }

  Future<JadwalPelajaranResponse> getJadwalPelajaran({
    int? semuaRuanganId,
  }) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.jadwalPelajaran,
        queryParameters: {
          if (semuaRuanganId != null) 'semua_ruangan_id': semuaRuanganId,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return JadwalPelajaranResponse.fromJson(response.data['data']);
      } else {
        throw Exception(
          response.data['message'] ?? 'Gagal memuat jadwal pelajaran',
        );
      }
    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data['message'] != null) {
        throw Exception(e.response!.data['message']);
      }
      throw Exception('Gagal memuat jadwal pelajaran: ${e.message}');
    }
  }

  Future<JadwalUjianResponse> getJadwalUjian({
    int? tahunId,
    int? ruanganId,
    int? ujianId,
  }) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.jadwalUjian,
        queryParameters: {
          if (tahunId != null) 'tahun_id': tahunId,
          if (ruanganId != null) 'ruangan_id': ruanganId,
          if (ujianId != null && ujianId > 0) 'ujian_id': ujianId,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return JadwalUjianResponse.fromJson(response.data['data']);
      } else {
        throw Exception(
          response.data['message'] ?? 'Gagal memuat jadwal ujian',
        );
      }
    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data['message'] != null) {
        throw Exception(e.response!.data['message']);
      }
      throw Exception('Gagal memuat jadwal ujian: ${e.message}');
    }
  }
}
