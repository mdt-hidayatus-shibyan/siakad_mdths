import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/dokumen_model.dart';
import '../models/jadwal_model.dart';
import '../models/kenaikan_model.dart';
import '../models/nilai_model.dart';

class AkademikRepository {
  final Dio _dio = ApiClient().dio;

  Future<RekapNilaiAnakModel?> getNilaiAnak(int anakId) async {
    try {
      final res = await _dio.get('${ApiConstants.nilaiAnak}/$anakId');
      if (res.statusCode == 200 && res.data['success'] == true) {
        return RekapNilaiAnakModel.fromJson(res.data['data']);
      }
    } catch (_) {}
    return null;
  }

  Future<JadwalDetailAnakModel?> getJadwalAnak(int anakId) async {
    try {
      final res = await _dio.get('${ApiConstants.jadwalAnak}/$anakId');
      if (res.statusCode == 200 &&
          res.data['success'] == true &&
          res.data['data'] != null) {
        return JadwalDetailAnakModel.fromJson(res.data['data']);
      }
    } catch (_) {}
    return null;
  }

  Future<KenaikanAnakModel?> getKenaikanAnak(int anakId) async {
    try {
      final res = await _dio.get('${ApiConstants.kenaikanAnak}/$anakId');
      if (res.statusCode == 200 &&
          res.data['success'] == true &&
          res.data['data'] != null) {
        return KenaikanAnakModel.fromJson(res.data['data']);
      }
    } catch (_) {}
    return null;
  }

  Future<DokumenGroupModel?> getDokumenAnak(int anakId) async {
    try {
      final res = await _dio.get('${ApiConstants.dokumenAnak}/$anakId');
      if (res.statusCode == 200 && res.data['success'] == true) {
        return DokumenGroupModel.fromJson(res.data['data']);
      }
    } catch (_) {}
    return null;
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
