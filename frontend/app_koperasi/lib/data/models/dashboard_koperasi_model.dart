import 'penjualan_koperasi_model.dart';
import 'produk_koperasi_model.dart';

class TopProdukItem {
  final String kodeItem;
  final String namaItem;
  final String tipeItem;
  final String satuan;
  final int totalTerjual;
  final double totalNominal;

  TopProdukItem({
    required this.kodeItem,
    required this.namaItem,
    required this.tipeItem,
    required this.satuan,
    required this.totalTerjual,
    required this.totalNominal,
  });

  factory TopProdukItem.fromJson(Map<String, dynamic> json) {
    return TopProdukItem(
      kodeItem: json['kode_item']?.toString() ?? '',
      namaItem: json['nama_item']?.toString() ?? '-',
      tipeItem: json['tipe_item']?.toString() ?? 'Produk',
      satuan: json['satuan']?.toString() ?? 'pcs',
      totalTerjual: (json['total_terjual'] as num?)?.toInt() ?? 0,
      totalNominal: (json['total_nominal'] as num?)?.toDouble() ?? 0,
    );
  }
}

class DashboardKoperasiModel {
  final double omzetHariIni;
  final double labaHariIni;
  final int trxHariIni;
  final double omzetBulanIni;
  final double labaBulanIni;
  final int trxBulanIni;
  final int totalProduk;
  final int totalProdukAktif;
  final int totalPaket;
  final int stokMenipisCount;
  final double totalHutangAktif;
  final int countHutangAktif;
  final List<ProdukKoperasiModel> stokMenipis;
  final List<TopProdukItem> topProduk;
  final List<PenjualanKoperasiModel> transaksiTerbaru;

  DashboardKoperasiModel({
    required this.omzetHariIni,
    required this.labaHariIni,
    required this.trxHariIni,
    required this.omzetBulanIni,
    required this.labaBulanIni,
    required this.trxBulanIni,
    required this.totalProduk,
    required this.totalProdukAktif,
    required this.totalPaket,
    required this.stokMenipisCount,
    required this.totalHutangAktif,
    required this.countHutangAktif,
    required this.stokMenipis,
    required this.topProduk,
    required this.transaksiTerbaru,
  });

  factory DashboardKoperasiModel.fromJson(Map<String, dynamic> json) {
    final r = (json['ringkasan'] as Map<String, dynamic>?) ?? {};
    final rawStok = (json['stok_menipis'] as List<dynamic>?) ?? [];
    final rawTop = (json['top_produk'] as List<dynamic>?) ?? [];
    final rawTrx = (json['transaksi_terbaru'] as List<dynamic>?) ?? [];

    return DashboardKoperasiModel(
      omzetHariIni: (r['omzet_hari_ini'] as num?)?.toDouble() ?? 0,
      labaHariIni: (r['laba_hari_ini'] as num?)?.toDouble() ?? 0,
      trxHariIni: (r['trx_hari_ini'] as num?)?.toInt() ?? 0,
      omzetBulanIni: (r['omzet_bulan_ini'] as num?)?.toDouble() ?? 0,
      labaBulanIni: (r['laba_bulan_ini'] as num?)?.toDouble() ?? 0,
      trxBulanIni: (r['trx_bulan_ini'] as num?)?.toInt() ?? 0,
      totalProduk: (r['total_produk'] as num?)?.toInt() ?? 0,
      totalProdukAktif: (r['total_produk_aktif'] as num?)?.toInt() ?? 0,
      totalPaket: (r['total_paket'] as num?)?.toInt() ?? 0,
      stokMenipisCount: (r['stok_menipis_count'] as num?)?.toInt() ?? 0,
      totalHutangAktif: (r['total_hutang_aktif'] as num?)?.toDouble() ?? 0,
      countHutangAktif: (r['count_hutang_aktif'] as num?)?.toInt() ?? 0,
      stokMenipis: rawStok
          .whereType<Map<String, dynamic>>()
          .map(ProdukKoperasiModel.fromJson)
          .toList(),
      topProduk: rawTop
          .whereType<Map<String, dynamic>>()
          .map(TopProdukItem.fromJson)
          .toList(),
      transaksiTerbaru: rawTrx
          .whereType<Map<String, dynamic>>()
          .map(PenjualanKoperasiModel.fromJson)
          .toList(),
    );
  }
}
