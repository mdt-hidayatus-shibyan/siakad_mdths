import '../../core/network/api_client.dart';

class SpmbTahunPelajaran {
  final int id;
  final String namaHijriyah;
  final String namaMasehi;
  final bool isActive;
  final String label;
  final List<SpmbBiayaItem> biayaSpmb;

  SpmbTahunPelajaran({
    required this.id,
    required this.namaHijriyah,
    required this.namaMasehi,
    this.isActive = false,
    required this.label,
    this.biayaSpmb = const [],
  });

  factory SpmbTahunPelajaran.fromJson(Map<String, dynamic> json) {
    final rawBiaya = json['biaya_spmb'] as List<dynamic>? ?? [];
    return SpmbTahunPelajaran(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      namaHijriyah: json['nama_hijriyah']?.toString() ?? '-',
      namaMasehi: json['nama_masehi']?.toString() ?? '-',
      isActive: json['is_active'] == true || json['is_active'] == 1,
      label: json['label']?.toString() ?? '-',
      biayaSpmb: rawBiaya
          .map((e) => SpmbBiayaItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class SpmbKampungItem {
  final int id;
  final String kode;
  final String namaKampung;

  SpmbKampungItem({
    required this.id,
    required this.kode,
    required this.namaKampung,
  });

  factory SpmbKampungItem.fromJson(Map<String, dynamic> json) {
    return SpmbKampungItem(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      kode: json['kode']?.toString() ?? '',
      namaKampung: json['nama_kampung']?.toString() ?? '-',
    );
  }
}

class SpmbLevelItem {
  final int id;
  final String namaLevel;
  final String namaTingkat;
  final String? kodeWarna;

  SpmbLevelItem({
    required this.id,
    required this.namaLevel,
    required this.namaTingkat,
    this.kodeWarna,
  });

  factory SpmbLevelItem.fromJson(Map<String, dynamic> json) {
    return SpmbLevelItem(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      namaLevel: json['nama_level']?.toString() ?? '-',
      namaTingkat: json['nama_tingkat']?.toString() ?? '-',
      kodeWarna: json['kode_warna']?.toString(),
    );
  }
}

class SpmbBiayaItem {
  final int id;
  final int? tahunPelajaranId;
  final String kodeTagihan;
  final String namaTagihan;
  final int nominal;
  final int? levelId;

  SpmbBiayaItem({
    required this.id,
    this.tahunPelajaranId,
    required this.kodeTagihan,
    required this.namaTagihan,
    required this.nominal,
    this.levelId,
  });

  factory SpmbBiayaItem.fromJson(Map<String, dynamic> json) {
    return SpmbBiayaItem(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      tahunPelajaranId: json['tahun_pelajaran_id'] is int
          ? json['tahun_pelajaran_id']
          : int.tryParse('${json['tahun_pelajaran_id'] ?? ''}'),
      kodeTagihan: json['kode_tagihan']?.toString() ?? '',
      namaTagihan: json['nama_tagihan']?.toString() ?? '-',
      nominal: json['nominal'] is int
          ? json['nominal']
          : int.tryParse('${json['nominal']}') ?? 0,
      levelId: json['level_id'] is int
          ? json['level_id']
          : int.tryParse('${json['level_id'] ?? ''}'),
    );
  }
}

class SpmbMetaModel {
  final SpmbTahunPelajaran? tahunPelajaran;
  final List<SpmbTahunPelajaran> tahunPelajarans;
  final List<SpmbKampungItem> kampungs;
  final List<SpmbLevelItem> levels;
  final List<SpmbBiayaItem> biayaSpmb;

  SpmbMetaModel({
    this.tahunPelajaran,
    this.tahunPelajarans = const [],
    this.kampungs = const [],
    this.levels = const [],
    this.biayaSpmb = const [],
  });

  factory SpmbMetaModel.fromJson(Map<String, dynamic> json) {
    final tp = json['tahun_pelajaran'];
    final rawTps = json['tahun_pelajarans'] as List<dynamic>? ?? [];
    final rawKampungs = json['kampungs'] as List<dynamic>? ?? [];
    final rawLevels = json['levels'] as List<dynamic>? ?? [];
    final rawBiaya = json['biaya_spmb'] as List<dynamic>? ?? [];

    return SpmbMetaModel(
      tahunPelajaran: tp is Map<String, dynamic>
          ? SpmbTahunPelajaran.fromJson(tp)
          : null,
      tahunPelajarans: rawTps
          .map((e) => SpmbTahunPelajaran.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      kampungs: rawKampungs
          .map((e) => SpmbKampungItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      levels: rawLevels
          .map((e) => SpmbLevelItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      biayaSpmb: rawBiaya
          .map((e) => SpmbBiayaItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  List<SpmbBiayaItem> biayaForTahunAndLevel(
    int? tahunPelajaranId,
    int? levelId,
  ) {
    List<SpmbBiayaItem> source = biayaSpmb;
    if (tahunPelajaranId != null && tahunPelajarans.isNotEmpty) {
      final matchedTp = tahunPelajarans
          .where((tp) => tp.id == tahunPelajaranId)
          .firstOrNull;
      if (matchedTp != null) {
        source = matchedTp.biayaSpmb;
      }
    }
    if (levelId == null) return source;
    return source
        .where((b) => b.levelId == null || b.levelId == levelId)
        .toList();
  }

  int estimasiTotalForTahunAndLevel(int? tahunPelajaranId, int? levelId) {
    return biayaForTahunAndLevel(
      tahunPelajaranId,
      levelId,
    ).fold(0, (sum, item) => sum + item.nominal);
  }
}

class SpmbWaliSummary {
  final int id;
  final String noRegistrasi;
  final String noKk;
  final String kepalaKeluarga;
  final String namaKepalaKeluarga;
  final String noHp;
  final String alamatDetail;
  final int? kampungId;
  final String namaKampung;

  SpmbWaliSummary({
    required this.id,
    required this.noRegistrasi,
    required this.noKk,
    required this.kepalaKeluarga,
    required this.namaKepalaKeluarga,
    required this.noHp,
    required this.alamatDetail,
    this.kampungId,
    required this.namaKampung,
  });

  factory SpmbWaliSummary.fromJson(Map<String, dynamic> json) {
    return SpmbWaliSummary(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      noRegistrasi: json['no_registrasi']?.toString() ?? '-',
      noKk: json['no_kk']?.toString() ?? '-',
      kepalaKeluarga: json['kepala_keluarga']?.toString() ?? 'Ayah',
      namaKepalaKeluarga: json['nama_kepala_keluarga']?.toString() ?? '-',
      noHp: json['no_hp']?.toString() ?? '',
      alamatDetail: json['alamat_detail']?.toString() ?? '',
      kampungId: json['kampung_id'] is int
          ? json['kampung_id']
          : int.tryParse('${json['kampung_id'] ?? ''}'),
      namaKampung: json['nama_kampung']?.toString() ?? '-',
    );
  }
}

class PendaftaranSpmbModel {
  final int id;
  final String nomorPendaftaran;
  final String tahunPelajaran;
  final int levelId;
  final String namaLevel;
  final String namaTingkat;
  final String namaLengkap;
  final String? namaPanggilan;
  final String jenisKelamin;
  final String? tempatLahir;
  final String? tanggalLahir;
  final int? anakKe;
  final String hubKel;
  final String? namaAyah;
  final String statusAyah;
  final String? namaIbu;
  final String statusIbu;
  final String? fotoUrl;
  final String statusPendaftaran;
  final String? catatanAdmin;
  final String? nismDiberikan;
  final int nominalBiaya;
  final List<SpmbBiayaItem> rincianBiaya;
  final String statusPembayaran;
  final String tanggalDaftar;
  final String? tanggalVerifikasi;
  final String waliNama;
  final String waliNoRegistrasi;
  final String waliKampung;
  final String? buktiUrl;
  final String? buktiCetakUrl;

  PendaftaranSpmbModel({
    required this.id,
    required this.nomorPendaftaran,
    required this.tahunPelajaran,
    required this.levelId,
    required this.namaLevel,
    required this.namaTingkat,
    required this.namaLengkap,
    this.namaPanggilan,
    required this.jenisKelamin,
    this.tempatLahir,
    this.tanggalLahir,
    this.anakKe,
    required this.hubKel,
    this.namaAyah,
    required this.statusAyah,
    this.namaIbu,
    required this.statusIbu,
    this.fotoUrl,
    required this.statusPendaftaran,
    this.catatanAdmin,
    this.nismDiberikan,
    required this.nominalBiaya,
    this.rincianBiaya = const [],
    required this.statusPembayaran,
    required this.tanggalDaftar,
    this.tanggalVerifikasi,
    required this.waliNama,
    required this.waliNoRegistrasi,
    required this.waliKampung,
    this.buktiUrl,
    this.buktiCetakUrl,
  });

  bool get isDiterima => statusPendaftaran == 'Diterima';
  bool get isDitolak => statusPendaftaran == 'Ditolak';
  bool get isMenunggu => statusPendaftaran == 'Menunggu Verifikasi';

  factory PendaftaranSpmbModel.fromJson(Map<String, dynamic> json) {
    return PendaftaranSpmbModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      nomorPendaftaran: json['nomor_pendaftaran']?.toString() ?? '-',
      tahunPelajaran: json['tahun_pelajaran']?.toString() ?? '-',
      levelId: json['level_id'] is int
          ? json['level_id']
          : int.tryParse('${json['level_id'] ?? 0}') ?? 0,
      namaLevel: json['nama_level']?.toString() ?? '-',
      namaTingkat: json['nama_tingkat']?.toString() ?? '-',
      namaLengkap: json['nama_lengkap']?.toString() ?? '-',
      namaPanggilan: json['nama_panggilan']?.toString(),
      jenisKelamin: json['jenis_kelamin']?.toString() ?? 'L',
      tempatLahir: json['tempat_lahir']?.toString(),
      tanggalLahir: json['tanggal_lahir']?.toString(),
      anakKe: json['anak_ke'] is int
          ? json['anak_ke']
          : int.tryParse('${json['anak_ke'] ?? ''}'),
      hubKel: json['hub_kel']?.toString() ?? 'Anak Kandung',
      namaAyah: json['nama_ayah']?.toString(),
      statusAyah: json['status_ayah']?.toString() ?? 'Hidup',
      namaIbu: json['nama_ibu']?.toString(),
      statusIbu: json['status_ibu']?.toString() ?? 'Hidup',
      fotoUrl: ApiClient.resolveImageUrl(json['foto_url']?.toString()),
      statusPendaftaran:
          json['status_pendaftaran']?.toString() ?? 'Menunggu Verifikasi',
      catatanAdmin: json['catatan_admin']?.toString(),
      nismDiberikan: json['nism_diberikan']?.toString(),
      nominalBiaya: json['nominal_biaya'] is int
          ? json['nominal_biaya']
          : int.tryParse('${json['nominal_biaya'] ?? 0}') ?? 0,
      rincianBiaya: (json['rincian_biaya'] as List<dynamic>? ?? [])
          .map((e) => SpmbBiayaItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      statusPembayaran: json['status_pembayaran']?.toString() ?? 'Belum Lunas',
      tanggalDaftar: json['tanggal_daftar']?.toString() ?? '-',
      tanggalVerifikasi: json['tanggal_verifikasi']?.toString(),
      waliNama: json['wali_nama']?.toString() ?? '-',
      waliNoRegistrasi: json['wali_no_registrasi']?.toString() ?? '-',
      waliKampung: json['wali_kampung']?.toString() ?? '-',
      buktiUrl: ApiClient.resolveWebUrl(json['bukti_url']?.toString()),
      buktiCetakUrl: ApiClient.resolveWebUrl(
        json['bukti_cetak_url']?.toString(),
      ),
    );
  }
}
