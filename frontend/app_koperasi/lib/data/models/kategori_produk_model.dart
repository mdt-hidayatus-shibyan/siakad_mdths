class KategoriProdukModel {
  final int id;
  final String namaKategori;
  final String slug;
  final String? keterangan;
  final bool isActive;
  final int produksCount;

  KategoriProdukModel({
    required this.id,
    required this.namaKategori,
    required this.slug,
    this.keterangan,
    this.isActive = true,
    this.produksCount = 0,
  });

  factory KategoriProdukModel.fromJson(Map<String, dynamic> json) {
    return KategoriProdukModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      namaKategori: json['nama_kategori']?.toString() ?? '-',
      slug: json['slug']?.toString() ?? '',
      keterangan: json['keterangan']?.toString(),
      isActive: json['is_active'] == true || json['is_active'] == 1,
      produksCount: (json['produks_count'] as num?)?.toInt() ?? 0,
    );
  }
}
