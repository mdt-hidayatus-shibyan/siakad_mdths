class MutasiStokModel {
  final int id;
  final int produkId;
  final String kodeProduk;
  final String namaProduk;
  final String satuan;
  final String jenisMutasi;
  final int jumlah;
  final int stokSebelum;
  final int stokSesudah;
  final String? referensi;
  final String? keterangan;
  final String petugasNama;
  final String createdAt;

  MutasiStokModel({
    required this.id,
    required this.produkId,
    required this.kodeProduk,
    required this.namaProduk,
    required this.satuan,
    required this.jenisMutasi,
    required this.jumlah,
    required this.stokSebelum,
    required this.stokSesudah,
    this.referensi,
    this.keterangan,
    required this.petugasNama,
    required this.createdAt,
  });

  bool get isMasuk => jumlah >= 0;

  String get jenisLabel {
    switch (jenisMutasi) {
      case 'Stok_Awal':
        return 'Stok Awal';
      case 'Stok_Masuk':
        return 'Stok Masuk';
      case 'Penjualan':
        return 'Penjualan';
      case 'Penjualan_Paket':
        return 'Penjualan Paket';
      case 'Penyesuaian_Opname':
        return 'Stock Opname';
      case 'Pembatalan_Transaksi':
        return 'Pembatalan / Void';
      default:
        return jenisMutasi;
    }
  }

  factory MutasiStokModel.fromJson(Map<String, dynamic> json) {
    return MutasiStokModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      produkId: (json['produk_id'] as num?)?.toInt() ?? 0,
      kodeProduk: json['kode_produk']?.toString() ?? '-',
      namaProduk: json['nama_produk']?.toString() ?? '-',
      satuan: json['satuan']?.toString() ?? 'pcs',
      jenisMutasi: json['jenis_mutasi']?.toString() ?? '-',
      jumlah: (json['jumlah'] as num?)?.toInt() ?? 0,
      stokSebelum: (json['stok_sebelum'] as num?)?.toInt() ?? 0,
      stokSesudah: (json['stok_sesudah'] as num?)?.toInt() ?? 0,
      referensi: json['referensi']?.toString(),
      keterangan: json['keterangan']?.toString(),
      petugasNama: json['petugas_nama']?.toString() ?? '-',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}
