import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/mutasi_stok_model.dart';

class StokRepository {
  final ApiClient _client = ApiClient();

  Future<List<MutasiStokModel>> getMutasi({
    int page = 1,
    int? produkId,
    String? jenisMutasi,
    String? search,
  }) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.stokMutasi,
        queryParameters: {
          'page': page,
          if (produkId != null) 'produk_id': produkId,
          if (jenisMutasi != null && jenisMutasi.isNotEmpty)
            'jenis_mutasi': jenisMutasi,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        final items = (response.data['data']?['items'] as List?) ?? [];
        return items
            .whereType<Map<String, dynamic>>()
            .map(MutasiStokModel.fromJson)
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<String> restock({
    required int produkId,
    required int jumlah,
    double? hargaBeli,
    String? referensi,
    required String keterangan,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.stokRestock,
        data: {
          'produk_id': produkId,
          'jumlah': jumlah,
          if (hargaBeli != null && hargaBeli > 0) 'harga_beli': hargaBeli,
          if (referensi != null && referensi.isNotEmpty) 'referensi': referensi,
          'keterangan': keterangan,
        },
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['message']?.toString() ?? 'Restock berhasil.';
      }
      throw Exception(response.data['message'] ?? 'Restock gagal.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<String> opname({
    required int produkId,
    required int stokFisik,
    required String keterangan,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.stokOpname,
        data: {
          'produk_id': produkId,
          'stok_fisik': stokFisik,
          'keterangan': keterangan,
        },
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['message']?.toString() ?? 'Opname berhasil.';
      }
      throw Exception(response.data['message'] ?? 'Stock opname gagal.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }
}
