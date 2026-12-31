import 'package:intl/intl.dart';
import '../../core/network/api_client.dart';

class PenjualanDetailModel {
  final int id;
  final String tipeItem; // Produk | Paket_Bundling
  final int? produkId;
  final int? paketKoperasiId;
  final String kodeItem;
  final String namaItem;
  final String satuan;
  final double hargaBeli;
  final double hargaJual;
  final int jumlah;
  final double diskonItem;
  final double subtotal;
  final double keuntungan;
  final List<Map<String, dynamic>> rincianPaket;

  PenjualanDetailModel({
    required this.id,
    required this.tipeItem,
    this.produkId,
    this.paketKoperasiId,
    required this.kodeItem,
    required this.namaItem,
    required this.satuan,
    required this.hargaBeli,
    required this.hargaJual,
    required this.jumlah,
    this.diskonItem = 0,
    required this.subtotal,
    this.keuntungan = 0,
    this.rincianPaket = const [],
  });

  factory PenjualanDetailModel.fromJson(Map<String, dynamic> json) {
    final rawKomp = (json['rincian_paket'] as List<dynamic>?) ?? [];
    return PenjualanDetailModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      tipeItem: json['tipe_item']?.toString() ?? 'Produk',
      produkId: (json['produk_id'] as num?)?.toInt(),
      paketKoperasiId: (json['paket_koperasi_id'] as num?)?.toInt(),
      kodeItem: json['kode_item']?.toString() ?? '',
      namaItem: json['nama_item']?.toString() ?? '',
      satuan: json['satuan']?.toString() ?? 'pcs',
      hargaBeli: (json['harga_beli'] as num?)?.toDouble() ?? 0,
      hargaJual: (json['harga_jual'] as num?)?.toDouble() ?? 0,
      jumlah: (json['jumlah'] as num?)?.toInt() ?? 1,
      diskonItem: (json['diskon_item'] as num?)?.toDouble() ?? 0,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      keuntungan: (json['keuntungan'] as num?)?.toDouble() ?? 0,
      rincianPaket: rawKomp
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(),
    );
  }
}

class PenjualanKoperasiModel {
  final int id;
  final String nomorNota;
  final String tanggal;
  final String petugasNama;
  final String jenisPelanggan;
  final int? muridId;
  final int? ustadzId;
  final String namaPelanggan;
  final int totalItem;
  final double totalHpp;
  final double subtotal;
  final double diskon;
  final double totalAkhir;
  final double labaKotor;
  final String metodePembayaran;
  final double nominalBayar;
  final double kembalian;
  final String status; // Selesai | Dibatalkan
  final String statusPembayaran; // Lunas | Belum_Lunas
  final String? tanggalPelunasan;
  final String? metodePelunasan;
  final String? petugasPelunasanNama;
  final double? saldoTabunganTerakhir;
  final String? nomorRekeningTabungan;
  final String? catatan;
  final String? catatanPelunasan;
  final String? cetakWebUrl;
  final List<PenjualanDetailModel> details;

  PenjualanKoperasiModel({
    required this.id,
    required this.nomorNota,
    required this.tanggal,
    required this.petugasNama,
    required this.jenisPelanggan,
    this.muridId,
    this.ustadzId,
    required this.namaPelanggan,
    required this.totalItem,
    this.totalHpp = 0,
    required this.subtotal,
    this.diskon = 0,
    required this.totalAkhir,
    this.labaKotor = 0,
    required this.metodePembayaran,
    this.nominalBayar = 0,
    this.kembalian = 0,
    required this.status,
    required this.statusPembayaran,
    this.tanggalPelunasan,
    this.metodePelunasan,
    this.petugasPelunasanNama,
    this.saldoTabunganTerakhir,
    this.nomorRekeningTabungan,
    this.catatan,
    this.catatanPelunasan,
    this.cetakWebUrl,
    this.details = const [],
  });

  bool get isDibatalkan => status == 'Dibatalkan';
  bool get isLunas => statusPembayaran == 'Lunas';
  bool get isPiutang => status == 'Selesai' && statusPembayaran == 'Belum_Lunas';

  String get metodeLabel {
    switch (metodePembayaran) {
      case 'Potong_Tabungan':
        return 'Potong Tabungan';
      case 'QRIS':
        return 'QRIS';
      case 'Transfer':
        return 'Transfer Bank';
      case 'Hutang':
        return 'Hutang / Tempo';
      default:
        return 'Tunai';
    }
  }

  String get tanggalFormatted {
    final dt = DateTime.tryParse(tanggal);
    if (dt == null) return tanggal;
    return DateFormat('dd/MM/yyyy HH:mm').format(dt);
  }

  factory PenjualanKoperasiModel.fromJson(Map<String, dynamic> json) {
    final rawDetails = (json['details'] as List<dynamic>?) ?? [];
    return PenjualanKoperasiModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nomorNota: json['nomor_nota']?.toString() ?? '-',
      tanggal: json['tanggal']?.toString() ?? '',
      petugasNama: json['petugas_nama']?.toString() ?? '-',
      jenisPelanggan: json['jenis_pelanggan']?.toString() ?? 'Umum',
      muridId: (json['murid_id'] as num?)?.toInt(),
      ustadzId: (json['ustadz_id'] as num?)?.toInt(),
      namaPelanggan: json['nama_pelanggan']?.toString() ?? 'Pelanggan Umum',
      totalItem: (json['total_item'] as num?)?.toInt() ?? 0,
      totalHpp: (json['total_hpp'] as num?)?.toDouble() ?? 0,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      diskon: (json['diskon'] as num?)?.toDouble() ?? 0,
      totalAkhir: (json['total_akhir'] as num?)?.toDouble() ?? 0,
      labaKotor: (json['laba_kotor'] as num?)?.toDouble() ?? 0,
      metodePembayaran: json['metode_pembayaran']?.toString() ?? 'Tunai',
      nominalBayar: (json['nominal_bayar'] as num?)?.toDouble() ?? 0,
      kembalian: (json['kembalian'] as num?)?.toDouble() ?? 0,
      status: json['status']?.toString() ?? 'Selesai',
      statusPembayaran: json['status_pembayaran']?.toString() ?? 'Lunas',
      tanggalPelunasan: json['tanggal_pelunasan']?.toString(),
      metodePelunasan: json['metode_pelunasan']?.toString(),
      petugasPelunasanNama: json['petugas_pelunasan_nama']?.toString(),
      saldoTabunganTerakhir:
          (json['saldo_tabungan_terakhir'] as num?)?.toDouble(),
      nomorRekeningTabungan: json['nomor_rekening_tabungan']?.toString(),
      catatan: json['catatan']?.toString(),
      catatanPelunasan: json['catatan_pelunasan']?.toString(),
      cetakWebUrl: ApiClient.resolveWebUrl(json['cetak_web_url']?.toString()),
      details: rawDetails
          .whereType<Map<String, dynamic>>()
          .map(PenjualanDetailModel.fromJson)
          .toList(),
    );
  }
}
