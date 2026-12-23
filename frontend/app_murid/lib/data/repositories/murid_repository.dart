import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/anak_model.dart';
import '../models/pelanggaran_model.dart';

class MuridRepository {
  final Dio _dio = ApiClient().dio;

  Future<AnakModel?> getDetailAnak(int anakId) async {
    try {
      final res = await _dio.get('${ApiConstants.detailAnak}/$anakId');
      if (res.statusCode == 200 && res.data['success'] == true) {
        return AnakModel.fromJson(res.data['data']);
      }
    } catch (_) {}
    return null;
  }

  Future<RekapPelanggaranAnakModel?> getPelanggaranAnak(int anakId) async {
    try {
      final res = await _dio.get('${ApiConstants.pelanggaranAnak}/$anakId');
      if (res.statusCode == 200 && res.data['success'] == true) {
        return RekapPelanggaranAnakModel.fromJson(res.data['data']);
      }
    } catch (_) {}
    return null;
  }
}
