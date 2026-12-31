class LaporanTopItemModel {
  final String kodeItem;
  final String namaItem;
  final String tipeItem;
  final String satuan;
  final int totalQty;
  final double totalOmzet;
  final double totalProfit;

  LaporanTopItemModel({
    required this.kodeItem,
    required this.namaItem,
    required this.tipeItem,
    required this.satuan,
    required this.totalQty,
    required this.totalOmzet,
    required this.totalProfit,
  });

  factory LaporanTopItemModel.fromJson(Map<String, dynamic> json) {
    return LaporanTopItemModel(
      kodeItem: json['kode_item']?.toString() ?? '',
      namaItem: json['nama_item']?.toString() ?? '-',
      tipeItem: json['tipe_item']?.toString() ?? 'Produk',
      satuan: json['satuan']?.toString() ?? 'pcs',
      totalQty: (json['total_qty'] as num?)?.toInt() ?? 0,
      totalOmzet: (json['total_omzet'] as num?)?.toDouble() ?? 0,
      totalProfit: (json['total_profit'] as num?)?.toDouble() ?? 0,
    );
  }
}

class LaporanKoperasiModel {
  final String periodeType;
  final String judulPeriode;
  final String tanggalMulai;
  final String tanggalAkhir;
  final int totalTrx;
  final int totalItemTerjual;
  final double totalOmzet;
  final double totalHpp;
  final double totalDiskon;
  final double totalLabaKotor;
  final Map<String, double> rekapMetode;
  final Map<String, double> rekapPelanggan;
  final List<LaporanTopItemModel> topItem;

  LaporanKoperasiModel({
    required this.periodeType,
    required this.judulPeriode,
    required this.tanggalMulai,
    required this.tanggalAkhir,
    required this.totalTrx,
    required this.totalItemTerjual,
    required this.totalOmzet,
    required this.totalHpp,
    required this.totalDiskon,
    required this.totalLabaKotor,
    required this.rekapMetode,
    required this.rekapPelanggan,
    required this.topItem,
  });

  factory LaporanKoperasiModel.fromJson(Map<String, dynamic> json) {
    final r = (json['ringkasan'] as Map<String, dynamic>?) ?? {};
    final rawMetode = (json['rekap_metode'] as Map<String, dynamic>?) ?? {};
    final rawPelanggan = (json['rekap_pelanggan'] as Map<String, dynamic>?) ?? {};
    final rawTop = (json['top_item'] as List<dynamic>?) ?? [];

    return LaporanKoperasiModel(
      periodeType: json['periode_type']?.toString() ?? 'bulan',
      judulPeriode: json['judul_periode']?.toString() ?? '-',
      tanggalMulai: json['tanggal_mulai']?.toString() ?? '',
      tanggalAkhir: json['tanggal_akhir']?.toString() ?? '',
      totalTrx: (r['total_trx'] as num?)?.toInt() ?? 0,
      totalItemTerjual: (r['total_item_terjual'] as num?)?.toInt() ?? 0,
      totalOmzet: (r['total_omzet'] as num?)?.toDouble() ?? 0,
      totalHpp: (r['total_hpp'] as num?)?.toDouble() ?? 0,
      totalDiskon: (r['total_diskon'] as num?)?.toDouble() ?? 0,
      totalLabaKotor: (r['total_laba_kotor'] as num?)?.toDouble() ?? 0,
      rekapMetode: rawMetode.map((k, v) => MapEntry(k, (v as num?)?.toDouble() ?? 0)),
      rekapPelanggan: rawPelanggan.map((k, v) => MapEntry(k, (v as num?)?.toDouble() ?? 0)),
      topItem: rawTop
          .whereType<Map<String, dynamic>>()
          .map(LaporanTopItemModel.fromJson)
          .toList(),
    );
  }
}
