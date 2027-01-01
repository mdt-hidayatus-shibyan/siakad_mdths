import 'package:intl/intl.dart';
import '../../core/network/api_client.dart';

class PembelianDetailModel {
  final int id;
  final int produkId;
  final String kodeProduk;
  final String namaProduk;
  final String satuan;
  final int jumlah;
  final double hargaBeliSatuan;
  final double hargaJualSatuan;
  final double subtotal;

  PembelianDetailModel({
    required this.id,
    required this.produkId,
    required this.kodeProduk,
    required this.namaProduk,
    required this.satuan,
    required this.jumlah,
    required this.hargaBeliSatuan,
    required this.hargaJualSatuan,
    required this.subtotal,
  });

  factory PembelianDetailModel.fromJson(Map<String, dynamic> json) {
    return PembelianDetailModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      produkId: (json['produk_id'] as num?)?.toInt() ?? 0,
      kodeProduk: json['kode_produk']?.toString() ?? '',
      namaProduk: json['nama_produk']?.toString() ?? '-',
      satuan: json['satuan']?.toString() ?? 'pcs',
      jumlah: (json['jumlah'] as num?)?.toInt() ?? 0,
      hargaBeliSatuan: (json['harga_beli_satuan'] as num?)?.toDouble() ?? 0,
      hargaJualSatuan: (json['harga_jual_satuan'] as num?)?.toDouble() ?? 0,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
    );
  }
}

class PembelianKoperasiModel {
  final int id;
  final String nomorFaktur;
  final String? nomorFakturSupplier;
  final String supplier;
  final String tanggal;
  final String petugasNama;
  final int totalItem;
  final double totalNominal;
  final double ongkir;
  final double diskon;
  final double grandTotal;
  final String metodePembayaran;
  final double nominalBayar;
  final double sisaHutang;
  final String statusPembayaran;
  final String? tanggalJatuhTempo;
  final String? tanggalPelunasan;
  final String? metodePelunasan;
  final String? petugasPelunasanNama;
  final String? fotoFakturUrl;
  final String status;
  final String? catatan;
  final List<PembelianDetailModel> details;

  PembelianKoperasiModel({
    required this.id,
    required this.nomorFaktur,
    this.nomorFakturSupplier,
    required this.supplier,
    required this.tanggal,
    required this.petugasNama,
    required this.totalItem,
    required this.totalNominal,
    this.ongkir = 0,
    this.diskon = 0,
    required this.grandTotal,
    required this.metodePembayaran,
    this.nominalBayar = 0,
    this.sisaHutang = 0,
    required this.statusPembayaran,
    this.tanggalJatuhTempo,
    this.tanggalPelunasan,
    this.metodePelunasan,
    this.petugasPelunasanNama,
    this.fotoFakturUrl,
    required this.status,
    this.catatan,
    this.details = const [],
  });

  bool get isHutang => status == 'Selesai' && statusPembayaran == 'Belum_Lunas';
  bool get isDibatalkan => status == 'Dibatalkan';
  bool get isLunas => status == 'Selesai' && statusPembayaran == 'Lunas';

  String get metodeLabel {
    switch (metodePembayaran) {
      case 'Transfer_Bank':
        return 'Transfer Bank';
      case 'Hutang_Tempo':
      case 'Hutang_Supplier':
      case 'Hutang':
        return 'Hutang Tempo';
      default:
        return 'Tunai Kas';
    }
  }

  String get tanggalFormatted {
    final dt = DateTime.tryParse(tanggal);
    if (dt == null) return tanggal;
    return DateFormat('dd/MM/yyyy HH:mm').format(dt);
  }

  String get tanggalDateOnly {
    final dt = DateTime.tryParse(tanggal);
    if (dt == null) return tanggal.length >= 10 ? tanggal.substring(0, 10) : tanggal;
    return DateFormat('yyyy-MM-dd').format(dt);
  }

  factory PembelianKoperasiModel.fromJson(Map<String, dynamic> json) {
    final rawDetails = (json['details'] as List<dynamic>?) ?? [];
    return PembelianKoperasiModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nomorFaktur: json['nomor_faktur']?.toString() ?? '-',
      nomorFakturSupplier: json['nomor_faktur_supplier']?.toString(),
      supplier: json['supplier']?.toString() ?? '-',
      tanggal: json['tanggal']?.toString() ?? '',
      petugasNama: json['petugas_nama']?.toString() ?? '-',
      totalItem: (json['total_item'] as num?)?.toInt() ?? 0,
      totalNominal: (json['total_nominal'] as num?)?.toDouble() ?? 0,
      ongkir: (json['ongkir'] as num?)?.toDouble() ?? 0,
      diskon: (json['diskon'] as num?)?.toDouble() ?? 0,
      grandTotal: (json['grand_total'] as num?)?.toDouble() ?? 0,
      metodePembayaran: json['metode_pembayaran']?.toString() ?? 'Tunai_Kas',
      nominalBayar: (json['nominal_bayar'] as num?)?.toDouble() ?? 0,
      sisaHutang: (json['sisa_hutang'] as num?)?.toDouble() ?? 0,
      statusPembayaran: json['status_pembayaran']?.toString() ?? 'Lunas',
      tanggalJatuhTempo: json['tanggal_jatuh_tempo']?.toString(),
      tanggalPelunasan: json['tanggal_pelunasan']?.toString(),
      metodePelunasan: json['metode_pelunasan']?.toString(),
      petugasPelunasanNama: json['petugas_pelunasan_nama']?.toString(),
      fotoFakturUrl: ApiClient.resolveImageUrl(
        json['foto_faktur_url']?.toString(),
      ),
      status: json['status']?.toString() ?? 'Selesai',
      catatan: json['catatan']?.toString(),
      details: rawDetails
          .whereType<Map<String, dynamic>>()
          .map(PembelianDetailModel.fromJson)
          .toList(),
    );
  }
}
