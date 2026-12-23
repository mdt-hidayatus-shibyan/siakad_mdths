import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/kas_ruangan_model.dart';
import '../models/koperasi_model.dart';
import '../models/tabungan_model.dart';
import '../models/tagihan_model.dart';

class KeuanganRepository {
  final Dio _dio = ApiClient().dio;

  Future<RekapTagihanAnakModel?> getTagihanAnak(int anakId) async {
    try {
      final res = await _dio.get('${ApiConstants.tagihanAnak}/$anakId');
      if (res.statusCode == 200 && res.data['success'] == true) {
        return RekapTagihanAnakModel.fromJson(res.data['data']);
      }
    } catch (_) {}
    return null;
  }

  Future<RekapTagihanWaliModel?> getTagihanWali() async {
    try {
      final res = await _dio.get(ApiConstants.tagihanWali);
      if (res.statusCode == 200 && res.data['success'] == true) {
        return RekapTagihanWaliModel.fromJson(res.data['data']);
      }
    } catch (_) {}
    return null;
  }

  Future<TabunganAnakData?> getTabunganAnak(
    int anakId, {
    String? bulan,
    int? tabunganId,
  }) async {
    try {
      final res = await _dio.get(
        '${ApiConstants.tabunganAnak}/$anakId',
        queryParameters: {
          if (bulan != null) 'bulan': bulan,
          if (tabunganId != null) 'tabungan_id': tabunganId,
        },
      );
      if (res.statusCode == 200 && res.data['success'] == true) {
        return TabunganAnakData.fromJson(res.data['data']);
      }
    } catch (_) {}
    return null;
  }

  Future<KoperasiAnakData?> getKoperasiAnak(int anakId) async {
    try {
      final res = await _dio.get('${ApiConstants.koperasiAnak}/$anakId');
      if (res.statusCode == 200 && res.data['success'] == true) {
        return KoperasiAnakData.fromJson(res.data['data']);
      }
    } catch (_) {}
    return null;
  }

  Future<KasRuanganAnakData?> getKasRuanganAnak(int anakId) async {
    try {
      final res = await _dio.get('${ApiConstants.kasRuanganAnak}/$anakId');
      if (res.statusCode == 200 &&
          res.data['success'] == true &&
          res.data['data'] != null) {
        return KasRuanganAnakData.fromJson(res.data['data']);
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>> ajukanKomplainTabungan({
    required int transaksiId,
    required int nominalKlaim,
    required String alasan,
    String? fotoBukti,
  }) async {
    try {
      final res = await _dio.post(
        ApiConstants.tabunganKomplain,
        data: {
          'transaksi_id': transaksiId,
          'nominal_klaim': nominalKlaim,
          'alasan': alasan,
          if (fotoBukti != null) 'foto_bukti': fotoBukti,
        },
      );
      if (res.statusCode == 200 && res.data['success'] == true) {
        return {
          'success': true,
          'message': res.data['message'] ?? 'Komplain berhasil diajukan.',
          'data': res.data['data'],
        };
      }
      return {
        'success': false,
        'message': res.data['message'] ?? 'Gagal mengajukan komplain.',
      };
    } on DioException catch (e) {
      final msg =
          e.response?.data?['message'] ??
          e.message ??
          'Terjadi kesalahan jaringan.';
      return {'success': false, 'message': msg};
    } catch (e) {
      return {
        'success': false,
        'message': e.toString().replaceAll('Exception: ', ''),
      };
    }
  }

  Future<List<TabunganKomplainModel>> getRiwayatKomplainTabungan(
    int anakId,
  ) async {
    try {
      final res = await _dio.get('${ApiConstants.tabunganKomplain}/$anakId');
      if (res.statusCode == 200 && res.data['success'] == true) {
        final list = res.data['data']?['komplains'] as List<dynamic>? ?? [];
        return list.map((e) => TabunganKomplainModel.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  Future<Map<String, dynamic>> batalkanKomplainTabungan(int komplainId) async {
    try {
      final res = await _dio.post(
        '${ApiConstants.tabunganKomplain}/$komplainId/batal',
      );
      if (res.statusCode == 200 && res.data['success'] == true) {
        return {
          'success': true,
          'message': res.data['message'] ?? 'Komplain berhasil dibatalkan.',
        };
      }
      return {
        'success': false,
        'message': res.data['message'] ?? 'Gagal membatalkan komplain.',
      };
    } on DioException catch (e) {
      final msg =
          e.response?.data?['message'] ??
          e.message ??
          'Terjadi kesalahan jaringan.';
      return {'success': false, 'message': msg};
    } catch (e) {
      return {
        'success': false,
        'message': e.toString().replaceAll('Exception: ', ''),
      };
    }
  }
}
