import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/kategori_produk_model.dart';
import '../models/paket_koperasi_model.dart';
import '../models/pelanggan_koperasi_model.dart';
import '../models/penjualan_koperasi_model.dart';
import '../models/produk_koperasi_model.dart';

class PosKatalogResult {
  final List<KategoriProdukModel> kategoris;
  final List<ProdukKoperasiModel> produks;
  final List<PaketKoperasiModel> pakets;

  PosKatalogResult({
    required this.kategoris,
    required this.produks,
    required this.pakets,
  });
}

class BarcodeLookupResult {
  final String tipe; // Produk | Paket_Bundling
  final int id;
  final String kode;
  final String nama;
  final String satuan;
  final double hargaJual;
  final int stok;
  final String? fotoUrl;

  BarcodeLookupResult({
    required this.tipe,
    required this.id,
    required this.kode,
    required this.nama,
    required this.satuan,
    required this.hargaJual,
    required this.stok,
    this.fotoUrl,
  });
}

class PosRepository {
  final ApiClient _client = ApiClient();

  Future<PosKatalogResult> getKatalog() async {
    try {
      final response = await _client.dio.get(ApiConstants.posKatalog);
      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'] as Map<String, dynamic>;
        return PosKatalogResult(
          kategoris: ((data['kategoris'] as List?) ?? [])
              .whereType<Map<String, dynamic>>()
              .map(KategoriProdukModel.fromJson)
              .toList(),
          produks: ((data['produks'] as List?) ?? [])
              .whereType<Map<String, dynamic>>()
              .map(ProdukKoperasiModel.fromJson)
              .toList(),
          pakets: ((data['pakets'] as List?) ?? [])
              .whereType<Map<String, dynamic>>()
              .map(PaketKoperasiModel.fromJson)
              .toList(),
        );
      }
      throw Exception(response.data['message'] ?? 'Gagal memuat katalog POS.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<BarcodeLookupResult> cariBarcode(String barcode) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.posCariBarcode,
        queryParameters: {'barcode': barcode},
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        final tipe = response.data['tipe']?.toString() ?? 'Produk';
        final d = Map<String, dynamic>.from(response.data['data']);
        return BarcodeLookupResult(
          tipe: tipe,
          id: (d['id'] as num?)?.toInt() ?? 0,
          kode: d['kode']?.toString() ?? barcode,
          nama: d['nama']?.toString() ?? '-',
          satuan: d['satuan']?.toString() ?? 'pcs',
          hargaJual: (d['harga_jual'] as num?)?.toDouble() ?? 0,
          stok: (d['stok'] as num?)?.toInt() ?? 0,
          fotoUrl: ApiClient.resolveImageUrl(d['foto_url']?.toString()),
        );
      }
      throw Exception(response.data['message'] ?? 'Barcode tidak ditemukan.');
    } on DioException catch (e) {
      throw Exception(
        ApiClient.extractErrorMessage(e, fallback: 'Barcode tidak ditemukan.'),
      );
    }
  }

  Future<List<PelangganKoperasiModel>> cariPelanggan({
    required String tipe,
    required String query,
  }) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.posCariPelanggan,
        queryParameters: {'tipe': tipe, 'q': query},
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        final list = (response.data['data'] as List?) ?? [];
        return list
            .whereType<Map<String, dynamic>>()
            .map(PelangganKoperasiModel.fromJson)
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<List<PaketKoperasiModel>> getPaketRekomendasi(int levelId) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.posPaketRekomendasi,
        queryParameters: {'level_id': levelId},
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        final list = (response.data['data'] as List?) ?? [];
        return list
            .whereType<Map<String, dynamic>>()
            .map(PaketKoperasiModel.fromJson)
            .toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<PenjualanKoperasiModel> checkout(Map<String, dynamic> payload) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.posCheckout,
        data: payload,
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        return PenjualanKoperasiModel.fromJson(
          Map<String, dynamic>.from(response.data['data']),
        );
      }
      throw Exception(response.data['message'] ?? 'Checkout gagal diproses.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }

  Future<PenjualanKoperasiModel> getStruk(int id) async {
    try {
      final response = await _client.dio.get('${ApiConstants.posStruk}/$id');
      if (response.statusCode == 200 && response.data['success'] == true) {
        return PenjualanKoperasiModel.fromJson(
          Map<String, dynamic>.from(response.data['data']),
        );
      }
      throw Exception(response.data['message'] ?? 'Gagal memuat struk.');
    } on DioException catch (e) {
      throw Exception(ApiClient.extractErrorMessage(e));
    }
  }
}
