import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/presensi_model.dart';

class PresensiRepository {
  final Dio _dio = ApiClient().dio;

  Future<RekapPresensiAnakModel?> getPresensiAnak(
    int anakId, {
    String? tanggal,
  }) async {
    try {
      final res = await _dio.get(
        '${ApiConstants.presensiAnak}/$anakId',
        queryParameters: tanggal != null ? {'tanggal': tanggal} : null,
      );
      if (res.statusCode == 200 && res.data['success'] == true) {
        return RekapPresensiAnakModel.fromJson(res.data['data']);
      }
    } catch (_) {}
    return null;
  }
}
