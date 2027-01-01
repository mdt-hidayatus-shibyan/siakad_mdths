import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/pembelian_koperasi_model.dart';

class PembelianListResult {
  final double totalBelanjaBulanIni;
  final double totalHutangSupplier;
  final int countHutangSupplier;
  final List<PembelianKoperasiModel> items;

  PembelianListResult({
    required this.totalBelanjaBulanIni,
    required this.totalHutangSupplier,
    required this.countHutangSupplier,
    required this.items,
  });
}

class PembelianRepository {
  final ApiClient _client = ApiClient();

  Future<PembelianListResult> getList({
    String? search,
    String? statusPembayaran,
    String? status,
  }) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.pembelianList,
        queryParameters: {
          if (search != null && search.isNotEmpty) 'search': search,
          if (statusPembayaran != null && statusPembayaran.isNotEmpty)
            'status_pembayaran': statusPembayaran,
          if (status != null && status.isNotEmpty) 'status': status,
        },
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'] as Map<String, dynamic>;
        final r = (data['ringkasan'] as Map<String, dynamic>?) ?? {};
        final rawItems = (data['items'] as List?) ?? [];

        return PembelianListResult(
          totalBelanjaBulanIni:
              (r['total_belanja_bulan_ini'] as num?)?.toDouble() ?? 0,
          totalHutangSupplier:
              (r['total_hutang_supplier'] as num?)?.toDouble() ?? 0,
          countHutangSupplier:
              (r['count_hutang_supplier'] as num?)?.toInt() ?? 0,
          items: rawItems
              .whereType<Map<String, dynamic>>()
              .map(PembelianKoperasiModel.fromJson)
              .toList(),
        );
      }
      throw Exception(response.data['message'] ?? 'Gagal memuat data kulakan.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<PembelianKoperasiModel> getDetail(int id) async {
    try {
      final response = await _client.dio.get(ApiConstants.pembelianDetail(id));
      if (response.statusCode == 200 && response.data['success'] == true) {
        return PembelianKoperasiModel.fromJson(
          Map<String, dynamic>.from(response.data['data']),
        );
      }
      throw Exception(response.data['message'] ?? 'Gagal memuat detail faktur.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<dynamic> _buildPayload({
    required String supplier,
    String? nomorFakturSupplier,
    required String tanggal,
    required String metodePembayaran,
    double ongkir = 0,
    double diskon = 0,
    double nominalBayar = 0,
    String? tanggalJatuhTempo,
    bool updateHargaProduk = true,
    String? catatan,
    required List<Map<String, dynamic>> items,
    String? fotoFakturPath,
  }) async {
    if (fotoFakturPath != null && fotoFakturPath.isNotEmpty) {
      final form = FormData();
      form.fields.add(MapEntry('supplier', supplier));
      if (nomorFakturSupplier != null && nomorFakturSupplier.isNotEmpty) {
        form.fields.add(MapEntry('nomor_faktur_supplier', nomorFakturSupplier));
      }
      form.fields.add(MapEntry('tanggal', tanggal));
      form.fields.add(MapEntry('metode_pembayaran', metodePembayaran));
      form.fields.add(MapEntry('ongkir', ongkir.toString()));
      form.fields.add(MapEntry('diskon', diskon.toString()));
      form.fields.add(MapEntry('nominal_bayar', nominalBayar.toString()));
      if (tanggalJatuhTempo != null && tanggalJatuhTempo.isNotEmpty) {
        form.fields.add(MapEntry('tanggal_jatuh_tempo', tanggalJatuhTempo));
      }
      form.fields.add(
        MapEntry('update_harga_produk', updateHargaProduk ? '1' : '0'),
      );
      if (catatan != null && catatan.isNotEmpty) {
        form.fields.add(MapEntry('catatan', catatan));
      }
      for (int i = 0; i < items.length; i++) {
        items[i].forEach((k, v) {
          form.fields.add(MapEntry('items[$i][$k]', v.toString()));
        });
      }
      form.files.add(
        MapEntry('foto_faktur', await MultipartFile.fromFile(fotoFakturPath)),
      );
      return form;
    }

    return <String, dynamic>{
      'supplier': supplier,
      if (nomorFakturSupplier != null && nomorFakturSupplier.isNotEmpty)
        'nomor_faktur_supplier': nomorFakturSupplier,
      'tanggal': tanggal,
      'metode_pembayaran': metodePembayaran,
      'ongkir': ongkir,
      'diskon': diskon,
      'nominal_bayar': nominalBayar,
      if (tanggalJatuhTempo != null && tanggalJatuhTempo.isNotEmpty)
        'tanggal_jatuh_tempo': tanggalJatuhTempo,
      'update_harga_produk': updateHargaProduk ? 1 : 0,
      if (catatan != null && catatan.isNotEmpty) 'catatan': catatan,
      'items': items,
    };
  }

  Future<PembelianKoperasiModel> createPembelian({
    required String supplier,
    String? nomorFakturSupplier,
    required String tanggal,
    required String metodePembayaran,
    double ongkir = 0,
    double diskon = 0,
    double nominalBayar = 0,
    String? tanggalJatuhTempo,
    bool updateHargaProduk = true,
    String? catatan,
    required List<Map<String, dynamic>> items,
    String? fotoFakturPath,
  }) async {
    try {
      final payload = await _buildPayload(
        supplier: supplier,
        nomorFakturSupplier: nomorFakturSupplier,
        tanggal: tanggal,
        metodePembayaran: metodePembayaran,
        ongkir: ongkir,
        diskon: diskon,
        nominalBayar: nominalBayar,
        tanggalJatuhTempo: tanggalJatuhTempo,
        updateHargaProduk: updateHargaProduk,
        catatan: catatan,
        items: items,
        fotoFakturPath: fotoFakturPath,
      );

      final response = await _client.dio.post(
        ApiConstants.pembelianList,
        data: payload,
      );
      if (response.data['success'] == true) {
        return PembelianKoperasiModel.fromJson(
          Map<String, dynamic>.from(response.data['data']),
        );
      }
      throw Exception(response.data['message'] ?? 'Gagal menyimpan kulakan.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<PembelianKoperasiModel> updatePembelian({
    required int id,
    required String supplier,
    String? nomorFakturSupplier,
    required String tanggal,
    required String metodePembayaran,
    double ongkir = 0,
    double diskon = 0,
    double nominalBayar = 0,
    String? tanggalJatuhTempo,
    bool updateHargaProduk = true,
    String? catatan,
    required List<Map<String, dynamic>> items,
    String? fotoFakturPath,
  }) async {
    try {
      final payload = await _buildPayload(
        supplier: supplier,
        nomorFakturSupplier: nomorFakturSupplier,
        tanggal: tanggal,
        metodePembayaran: metodePembayaran,
        ongkir: ongkir,
        diskon: diskon,
        nominalBayar: nominalBayar,
        tanggalJatuhTempo: tanggalJatuhTempo,
        updateHargaProduk: updateHargaProduk,
        catatan: catatan,
        items: items,
        fotoFakturPath: fotoFakturPath,
      );

      final response = await _client.dio.post(
        ApiConstants.pembelianUpdate(id),
        data: payload,
      );
      if (response.data['success'] == true) {
        return PembelianKoperasiModel.fromJson(
          Map<String, dynamic>.from(response.data['data']),
        );
      }
      throw Exception(response.data['message'] ?? 'Gagal memperbarui kulakan.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<String> deletePembelian(int id) async {
    try {
      final response = await _client.dio.delete(ApiConstants.pembelianDelete(id));
      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['message']?.toString() ??
            'Faktur kulakan berhasil dihapus.';
      }
      throw Exception(response.data['message'] ?? 'Gagal menghapus kulakan.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<String> lunasi({
    required int id,
    required String metodePelunasan,
    double? nominalBayar,
    String? catatanPelunasan,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.pembelianLunasi(id),
        data: {
          'metode_pelunasan': metodePelunasan,
          if (nominalBayar != null) 'nominal_bayar': nominalBayar,
          if (catatanPelunasan != null && catatanPelunasan.isNotEmpty)
            'catatan_pelunasan': catatanPelunasan,
        },
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['message']?.toString() ??
            'Hutang supplier berhasil dilunasi.';
      }
      throw Exception(response.data['message'] ?? 'Pelunasan gagal.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<String> batal({required int id, required String alasan}) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.pembelianBatal(id),
        data: {'alasan': alasan},
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['message']?.toString() ??
            'Faktur kulakan berhasil dibatalkan.';
      }
      throw Exception(response.data['message'] ?? 'Pembatalan gagal.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }
}
