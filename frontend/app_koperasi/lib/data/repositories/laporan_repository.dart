import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/laporan_koperasi_model.dart';

class LaporanRepository {
  final ApiClient _client = ApiClient();

  Future<LaporanKoperasiModel> getLaporan({
    String periodeType = 'bulan',
    String? tanggal,
    String? bulan,
    String? tanggalMulai,
    String? tanggalAkhir,
    String? metodePembayaran,
    String? jenisPelanggan,
  }) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.laporanKoperasi,
        queryParameters: {
          'periode_type': periodeType,
          if (tanggal != null && tanggal.isNotEmpty) 'tanggal': tanggal,
          if (bulan != null && bulan.isNotEmpty) 'bulan': bulan,
          if (tanggalMulai != null && tanggalMulai.isNotEmpty)
            'tanggal_mulai': tanggalMulai,
          if (tanggalAkhir != null && tanggalAkhir.isNotEmpty)
            'tanggal_akhir': tanggalAkhir,
          if (metodePembayaran != null && metodePembayaran.isNotEmpty)
            'metode_pembayaran': metodePembayaran,
          if (jenisPelanggan != null && jenisPelanggan.isNotEmpty)
            'jenis_pelanggan': jenisPelanggan,
        },
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        return LaporanKoperasiModel.fromJson(
          Map<String, dynamic>.from(response.data['data']),
        );
      }
      throw Exception(response.data['message'] ?? 'Gagal memuat laporan.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }
}
