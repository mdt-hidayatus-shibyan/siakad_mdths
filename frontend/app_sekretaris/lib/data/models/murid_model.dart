import '../../core/network/api_client.dart';

class MuridModel {
  final int id;
  final String nism;
  final String? nisn;
  final String? nik;
  final String namaLengkap;
  final String? namaPanggilan;
  final String jenisKelamin;
  final String? tempatLahir;
  final String? tanggalLahir;
  final String? foto;
  final String? namaAyah;
  final String? statusAyah;
  final String? namaIbu;
  final String? statusIbu;
  final String? alamat;
  final String? kampung;
  final String? noHpWali;
  final String status;
  final bool isAktif;
  final String? statusKeterangan;
  final bool isYatim;
  final bool isSekretarisRuangan;
  final String? noHpSekretaris;

  MuridModel({
    required this.id,
    required this.nism,
    this.nisn,
    this.nik,
    required this.namaLengkap,
    this.namaPanggilan,
    required this.jenisKelamin,
    this.tempatLahir,
    this.tanggalLahir,
    this.foto,
    this.namaAyah,
    this.statusAyah,
    this.namaIbu,
    this.statusIbu,
    this.alamat,
    this.kampung,
    this.noHpWali,
    required this.status,
    bool? isAktif,
    this.statusKeterangan,
    required this.isYatim,
    this.isSekretarisRuangan = false,
    this.noHpSekretaris,
  }) : isAktif = isAktif ?? (status.trim().toLowerCase() == 'aktif');

  String get statusLabel => isAktif ? 'Aktif' : 'Tidak Aktif ($status)';

  factory MuridModel.fromJson(Map<String, dynamic> json) {
    return MuridModel(
      id: json['id'] ?? 0,
      nism: json['nism']?.toString() ?? '',
      nisn: json['nisn']?.toString(),
      nik: json['nik']?.toString(),
      namaLengkap:
          json['nama_lengkap']?.toString() ?? json['nama']?.toString() ?? '',
      namaPanggilan: json['nama_panggilan']?.toString(),
      jenisKelamin: json['jenis_kelamin']?.toString() ?? 'L',
      tempatLahir: json['tempat_lahir']?.toString(),
      tanggalLahir: json['tanggal_lahir']?.toString(),
      foto: ApiClient.resolveImageUrl(json['foto']?.toString()),
      namaAyah: json['nama_ayah']?.toString(),
      statusAyah: json['status_ayah']?.toString(),
      namaIbu: json['nama_ibu']?.toString(),
      statusIbu: json['status_ibu']?.toString(),
      alamat: json['alamat']?.toString(),
      kampung: json['kampung']?.toString(),
      noHpWali: json['no_hp_wali']?.toString(),
      status: json['status']?.toString() ?? 'Aktif',
      isAktif: json['is_aktif'] is bool
          ? json['is_aktif'] as bool
          : (json['status']?.toString() ?? 'Aktif').trim().toLowerCase() ==
                'aktif',
      statusKeterangan: json['status_keterangan']?.toString(),
      isYatim: json['is_yatim'] == true || json['is_yatim'] == 1,
      isSekretarisRuangan:
          json['is_sekretaris_ruangan'] == true ||
          json['is_sekretaris_ruangan'] == 1,
      noHpSekretaris: json['no_hp_sekretaris']?.toString(),
    );
  }
}
