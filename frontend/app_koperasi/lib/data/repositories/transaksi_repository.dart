import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/penjualan_koperasi_model.dart';

class TransaksiListResult {
  final double totalOmzet;
  final int totalTrx;
  final double totalHutangAktif;
  final int countHutangAktif;
  final List<PenjualanKoperasiModel> items;
  final int currentPage;
  final int lastPage;

  TransaksiListResult({
    required this.totalOmzet,
    required this.totalTrx,
    required this.totalHutangAktif,
    required this.countHutangAktif,
    required this.items,
    required this.currentPage,
    required this.lastPage,
  });
}

class TransaksiRepository {
  final ApiClient _client = ApiClient();

  Future<TransaksiListResult> getTransaksiList({
    int page = 1,
    String? search,
    String? statusPembayaran,
    String? status,
    String? metodePembayaran,
    String? tanggalMulai,
    String? tanggalAkhir,
  }) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.transaksiList,
        queryParameters: {
          'page': page,
          if (search != null && search.isNotEmpty) 'search': search,
          if (statusPembayaran != null && statusPembayaran.isNotEmpty)
            'status_pembayaran': statusPembayaran,
          if (status != null && status.isNotEmpty) 'status': status,
          if (metodePembayaran != null && metodePembayaran.isNotEmpty)
            'metode_pembayaran': metodePembayaran,
          if (tanggalMulai != null && tanggalMulai.isNotEmpty)
            'tanggal_mulai': tanggalMulai,
          if (tanggalAkhir != null && tanggalAkhir.isNotEmpty)
            'tanggal_akhir': tanggalAkhir,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'] as Map<String, dynamic>;
        final r = (data['ringkasan'] as Map<String, dynamic>?) ?? {};
        final p = (data['pagination'] as Map<String, dynamic>?) ?? {};
        final rawItems = (data['items'] as List?) ?? [];

        return TransaksiListResult(
          totalOmzet: (r['total_omzet'] as num?)?.toDouble() ?? 0,
          totalTrx: (r['total_trx'] as num?)?.toInt() ?? 0,
          totalHutangAktif: (r['total_hutang_aktif'] as num?)?.toDouble() ?? 0,
          countHutangAktif: (r['count_hutang_aktif'] as num?)?.toInt() ?? 0,
          items: rawItems
              .whereType<Map<String, dynamic>>()
              .map(PenjualanKoperasiModel.fromJson)
              .toList(),
          currentPage: (p['current_page'] as num?)?.toInt() ?? 1,
          lastPage: (p['last_page'] as num?)?.toInt() ?? 1,
        );
      }
      throw Exception(
        response.data['message'] ?? 'Gagal memuat riwayat transaksi.',
      );
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<PenjualanKoperasiModel> getDetail(int id) async {
    try {
      final response = await _client.dio.get(ApiConstants.transaksiDetail(id));
      if (response.statusCode == 200 && response.data['success'] == true) {
        return PenjualanKoperasiModel.fromJson(
          Map<String, dynamic>.from(response.data['data']),
        );
      }
      throw Exception(
        response.data['message'] ?? 'Gagal memuat detail transaksi.',
      );
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<String> lunasiHutang({
    required int id,
    required String metodePelunasan,
    double? nominalBayar,
    String? catatanPelunasan,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.transaksiLunasi(id),
        data: {
          'metode_pelunasan': metodePelunasan,
          if (nominalBayar != null) 'nominal_bayar': nominalBayar,
          if (catatanPelunasan != null && catatanPelunasan.isNotEmpty)
            'catatan_pelunasan': catatanPelunasan,
        },
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['message']?.toString() ??
            'Pelunasan hutang berhasil.';
      }
      throw Exception(response.data['message'] ?? 'Pelunasan hutang gagal.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<String> batalTransaksi({
    required int id,
    required String alasan,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.transaksiBatal(id),
        data: {'alasan': alasan},
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['message']?.toString() ??
            'Transaksi berhasil dibatalkan.';
      }
      throw Exception(response.data['message'] ?? 'Pembatalan transaksi gagal.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }
}
