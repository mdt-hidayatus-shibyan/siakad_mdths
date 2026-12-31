import '../../core/network/api_client.dart';

class PelangganKoperasiModel {
  final int id;
  final String tipe; // Murid | Ustadz
  final String nama;
  final String identitas;
  final String kelas;
  final int? levelId;
  final String? levelNama;
  final String? fotoUrl;
  final bool adaTabungan;
  final double saldoTabungan;
  final String? nomorRekening;
  final bool adaHutang;
  final double totalHutang;
  final int countHutang;

  PelangganKoperasiModel({
    required this.id,
    required this.tipe,
    required this.nama,
    required this.identitas,
    required this.kelas,
    this.levelId,
    this.levelNama,
    this.fotoUrl,
    this.adaTabungan = false,
    this.saldoTabungan = 0,
    this.nomorRekening,
    this.adaHutang = false,
    this.totalHutang = 0,
    this.countHutang = 0,
  });

  factory PelangganKoperasiModel.fromJson(Map<String, dynamic> json) {
    return PelangganKoperasiModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      tipe: json['tipe']?.toString() ?? 'Murid',
      nama: json['nama']?.toString() ?? '-',
      identitas: json['identitas']?.toString() ?? '-',
      kelas: json['kelas']?.toString() ?? '-',
      levelId: (json['level_id'] as num?)?.toInt(),
      levelNama: json['level_nama']?.toString(),
      fotoUrl: ApiClient.resolveImageUrl(json['foto_url']?.toString()),
      adaTabungan: json['ada_tabungan'] == true,
      saldoTabungan: (json['saldo_tabungan'] as num?)?.toDouble() ?? 0,
      nomorRekening: json['nomor_rekening']?.toString(),
      adaHutang: json['ada_hutang'] == true,
      totalHutang: (json['total_hutang'] as num?)?.toDouble() ?? 0,
      countHutang: (json['count_hutang'] as num?)?.toInt() ?? 0,
    );
  }
}
