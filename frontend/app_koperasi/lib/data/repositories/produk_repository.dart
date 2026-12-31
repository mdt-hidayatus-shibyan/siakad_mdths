import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/kategori_produk_model.dart';
import '../models/paket_koperasi_model.dart';
import '../models/produk_koperasi_model.dart';

class ProdukRepository {
  final ApiClient _client = ApiClient();

  Future<List<KategoriProdukModel>> getKategoris() async {
    try {
      final response = await _client.dio.get(ApiConstants.kategoriList);
      if (response.statusCode == 200 && response.data['success'] == true) {
        final list = (response.data['data'] as List?) ?? [];
        return list
            .whereType<Map<String, dynamic>>()
            .map(KategoriProdukModel.fromJson)
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<void> createKategori(String nama, {String? keterangan}) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.kategoriList,
        data: {
          'nama_kategori': nama,
          if (keterangan != null && keterangan.isNotEmpty)
            'keterangan': keterangan,
        },
      );
      if (response.data['success'] != true) {
        throw Exception(
          response.data['message'] ?? 'Gagal menambahkan kategori.',
        );
      }
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<List<ProdukKoperasiModel>> getProduks({
    int? kategoriId,
    String? stokFilter,
    String? status,
    String? search,
  }) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.produkList,
        queryParameters: {
          if (kategoriId != null) 'kategori_id': kategoriId,
          if (stokFilter != null && stokFilter.isNotEmpty)
            'stok_filter': stokFilter,
          if (status != null && status.isNotEmpty) 'status': status,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        final list = (response.data['data'] as List?) ?? [];
        return list
            .whereType<Map<String, dynamic>>()
            .map(ProdukKoperasiModel.fromJson)
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<ProdukKoperasiModel> saveProduk({
    int? id,
    required int kategoriId,
    String? kodeProduk,
    required String namaProduk,
    required String satuan,
    required double hargaBeli,
    required double hargaJual,
    int? stok,
    int stokMinimum = 5,
    String status = 'Aktif',
    String? keterangan,
    String? fotoPath,
  }) async {
    try {
      final map = <String, dynamic>{
        'kategori_id': kategoriId,
        if (kodeProduk != null && kodeProduk.trim().isNotEmpty)
          'kode_produk': kodeProduk.trim(),
        'nama_produk': namaProduk.trim(),
        'satuan': satuan.trim(),
        'harga_beli': hargaBeli,
        'harga_jual': hargaJual,
        if (id == null && stok != null) 'stok': stok,
        'stok_minimum': stokMinimum,
        'status': status,
        if (keterangan != null && keterangan.trim().isNotEmpty)
          'keterangan': keterangan.trim(),
      };

      dynamic body = map;
      if (fotoPath != null && fotoPath.isNotEmpty) {
        map['foto'] = await MultipartFile.fromFile(fotoPath);
        body = FormData.fromMap(map);
      }

      final url = id == null
          ? ApiConstants.produkList
          : ApiConstants.produkUpdate(id);
      final response = await _client.dio.post(url, data: body);

      if (response.data['success'] == true) {
        return ProdukKoperasiModel.fromJson(
          Map<String, dynamic>.from(response.data['data']),
        );
      }
      throw Exception(response.data['message'] ?? 'Gagal menyimpan produk.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<ProdukKoperasiModel> toggleProdukStatus(int id) async {
    try {
      final response = await _client.dio.post(ApiConstants.produkToggle(id));
      if (response.statusCode == 200 && response.data['success'] == true) {
        return ProdukKoperasiModel.fromJson(
          Map<String, dynamic>.from(response.data['data']),
        );
      }
      throw Exception(response.data['message'] ?? 'Gagal mengubah status.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<List<PaketKoperasiModel>> getPakets({String? search}) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.paketList,
        queryParameters: {
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        final list = (response.data['data'] as List?) ?? [];
        return list
            .whereType<Map<String, dynamic>>()
            .map(PaketKoperasiModel.fromJson)
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }
}
