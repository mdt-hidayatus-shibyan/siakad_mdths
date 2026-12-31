import '../../core/network/api_client.dart';

class ProdukKoperasiModel {
  final int id;
  final int kategoriId;
  final String kategori;
  final String kodeProduk;
  final String namaProduk;
  final String satuan;
  final double hargaBeli;
  final double hargaJual;
  final int stok;
  final int stokMinimum;
  final bool isStokMenipis;
  final double marginLaba;
  final String status;
  final String? keterangan;
  final String? fotoUrl;

  ProdukKoperasiModel({
    required this.id,
    required this.kategoriId,
    required this.kategori,
    required this.kodeProduk,
    required this.namaProduk,
    required this.satuan,
    required this.hargaBeli,
    required this.hargaJual,
    required this.stok,
    required this.stokMinimum,
    required this.isStokMenipis,
    required this.marginLaba,
    required this.status,
    this.keterangan,
    this.fotoUrl,
  });

  bool get isAktif => status == 'Aktif';
  bool get isHabis => stok <= 0;

  factory ProdukKoperasiModel.fromJson(Map<String, dynamic> json) {
    final beli = (json['harga_beli'] as num?)?.toDouble() ?? 0;
    final jual = (json['harga_jual'] as num?)?.toDouble() ?? 0;
    final s = (json['stok'] as num?)?.toInt() ?? 0;
    final sMin = (json['stok_minimum'] as num?)?.toInt() ?? 5;

    return ProdukKoperasiModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      kategoriId: (json['kategori_id'] as num?)?.toInt() ?? 0,
      kategori: json['kategori']?.toString() ?? '-',
      kodeProduk: json['kode_produk']?.toString() ?? '',
      namaProduk: json['nama_produk']?.toString() ?? '',
      satuan: json['satuan']?.toString() ?? 'pcs',
      hargaBeli: beli,
      hargaJual: jual,
      stok: s,
      stokMinimum: sMin,
      isStokMenipis: json['is_stok_menipis'] == true || s <= sMin,
      marginLaba: (json['margin_laba'] as num?)?.toDouble() ??
          (jual - beli).clamp(0, double.infinity),
      status: json['status']?.toString() ?? 'Aktif',
      keterangan: json['keterangan']?.toString(),
      fotoUrl: ApiClient.resolveImageUrl(json['foto_url']?.toString()),
    );
  }
}
