import '../../core/network/api_client.dart';

class PaketKomponenItemModel {
  final int produkId;
  final String namaProduk;
  final String satuan;
  final int jumlah;
  final int stokSaatIni;

  PaketKomponenItemModel({
    required this.produkId,
    required this.namaProduk,
    required this.satuan,
    required this.jumlah,
    required this.stokSaatIni,
  });

  factory PaketKomponenItemModel.fromJson(Map<String, dynamic> json) {
    return PaketKomponenItemModel(
      produkId: (json['produk_id'] as num?)?.toInt() ?? 0,
      namaProduk: json['nama_produk']?.toString() ?? '-',
      satuan: json['satuan']?.toString() ?? 'pcs',
      jumlah: (json['jumlah'] as num?)?.toInt() ?? 1,
      stokSaatIni: (json['stok_saat_ini'] as num?)?.toInt() ?? 0,
    );
  }
}

class PaketKoperasiModel {
  final int id;
  final String kodePaket;
  final String namaPaket;
  final int? tingkatId;
  final String? tingkatNama;
  final int? levelId;
  final String levelNama;
  final double hargaPaket;
  final double totalHppKomponen;
  final int stokTersedia;
  final String? fotoUrl;
  final bool isActive;
  final int itemsCount;
  final List<PaketKomponenItemModel> items;

  PaketKoperasiModel({
    required this.id,
    required this.kodePaket,
    required this.namaPaket,
    this.tingkatId,
    this.tingkatNama,
    this.levelId,
    required this.levelNama,
    required this.hargaPaket,
    this.totalHppKomponen = 0,
    required this.stokTersedia,
    this.fotoUrl,
    this.isActive = true,
    this.itemsCount = 0,
    this.items = const [],
  });

  factory PaketKoperasiModel.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>?) ?? [];
    return PaketKoperasiModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      kodePaket: json['kode_paket']?.toString() ?? json['kode']?.toString() ?? '',
      namaPaket: json['nama_paket']?.toString() ?? json['nama']?.toString() ?? '',
      tingkatId: (json['tingkat_id'] as num?)?.toInt(),
      tingkatNama: json['tingkat_nama']?.toString(),
      levelId: (json['level_id'] as num?)?.toInt(),
      levelNama: json['level_nama']?.toString() ?? json['level']?.toString() ?? 'Semua Kelas',
      hargaPaket: (json['harga_paket'] as num?)?.toDouble() ??
          (json['harga_jual'] as num?)?.toDouble() ??
          0,
      totalHppKomponen: (json['total_hpp_komponen'] as num?)?.toDouble() ?? 0,
      stokTersedia: (json['stok_tersedia'] as num?)?.toInt() ??
          (json['stok'] as num?)?.toInt() ??
          0,
      fotoUrl: ApiClient.resolveImageUrl(json['foto_url']?.toString()),
      isActive: json['is_active'] == null ||
          json['is_active'] == true ||
          json['is_active'] == 1,
      itemsCount: (json['items_count'] as num?)?.toInt() ?? rawItems.length,
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(PaketKomponenItemModel.fromJson)
          .toList(),
    );
  }
}
