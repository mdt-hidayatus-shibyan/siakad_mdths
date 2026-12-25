class JadwalItemModel {
  final int id;
  final String hari;
  final String? jamKe;
  final String waktu;
  final String mapel;
  final String ustadz;
  final bool isUjian;

  JadwalItemModel({
    required this.id,
    required this.hari,
    this.jamKe,
    required this.waktu,
    required this.mapel,
    required this.ustadz,
    this.isUjian = false,
  });

  factory JadwalItemModel.fromJson(Map<String, dynamic> json) {
    return JadwalItemModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      hari: json['hari']?.toString() ?? 'Sabtu',
      jamKe: json['jam_ke']?.toString(),
      waktu: json['waktu']?.toString() ?? '14:00 - 14:45 WIB',
      mapel: json['mapel']?.toString() ?? 'Mata Pelajaran',
      ustadz: json['ustadz']?.toString() ?? 'Ustadz Pengampu',
      isUjian: json['is_ujian'] == true,
    );
  }
}

class UjianAktifInfoModel {
  final int id;
  final String namaUjian;
  final String tipeUjian;
  final String? tanggalMulai;
  final String? tanggalSelesai;
  final String periodeFormatted;

  UjianAktifInfoModel({
    required this.id,
    required this.namaUjian,
    required this.tipeUjian,
    this.tanggalMulai,
    this.tanggalSelesai,
    required this.periodeFormatted,
  });

  factory UjianAktifInfoModel.fromJson(Map<String, dynamic> json) {
    return UjianAktifInfoModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      namaUjian: json['nama_ujian']?.toString() ?? 'Ujian Madrasah',
      tipeUjian: json['tipe_ujian']?.toString() ?? 'Ujian',
      tanggalMulai: json['tanggal_mulai']?.toString(),
      tanggalSelesai: json['tanggal_selesai']?.toString(),
      periodeFormatted: json['periode_formatted']?.toString() ?? '-',
    );
  }
}

class JadwalUjianItemModel {
  final int id;
  final String tanggal;
  final String tanggalFormatted;
  final String hari;
  final String hariTanggal;
  final String hariTanggalSingkat;
  final String waktu;
  final String mapel;
  final String ustadz;
  final bool isHariIni;
  final bool isSelesai;

  JadwalUjianItemModel({
    required this.id,
    required this.tanggal,
    required this.tanggalFormatted,
    required this.hari,
    required this.hariTanggal,
    required this.hariTanggalSingkat,
    required this.waktu,
    required this.mapel,
    required this.ustadz,
    required this.isHariIni,
    required this.isSelesai,
  });

  factory JadwalUjianItemModel.fromJson(Map<String, dynamic> json) {
    return JadwalUjianItemModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      tanggal: json['tanggal']?.toString() ?? '',
      tanggalFormatted: json['tanggal_formatted']?.toString() ?? '-',
      hari: json['hari']?.toString() ?? '-',
      hariTanggal: json['hari_tanggal']?.toString() ?? '-',
      hariTanggalSingkat: json['hari_tanggal_singkat']?.toString() ?? '-',
      waktu: json['waktu']?.toString() ?? '07:30 - 09:00 WIB',
      mapel: json['mapel']?.toString() ?? 'Mata Pelajaran',
      ustadz: json['ustadz']?.toString() ?? 'Ustadz Pengawas',
      isHariIni: json['is_hari_ini'] == true,
      isSelesai: json['is_selesai'] == true,
    );
  }
}

class JadwalDetailAnakModel {
  final String ruangan;
  final String hariIni;
  final String tanggalHariIni;
  final String tanggalFormatted;
  final bool isLibur;
  final String? keteranganLibur;
  final bool isUjian;
  final bool isMasaUjian;
  final String? namaUjian;
  final UjianAktifInfoModel? ujianAktif;
  final List<JadwalItemModel> jadwalHariIni;
  final List<JadwalUjianItemModel> jadwalUjian;
  final List<JadwalItemModel> jadwalMingguan;

  JadwalDetailAnakModel({
    required this.ruangan,
    required this.hariIni,
    required this.tanggalHariIni,
    required this.tanggalFormatted,
    required this.isLibur,
    this.keteranganLibur,
    required this.isUjian,
    required this.isMasaUjian,
    this.namaUjian,
    this.ujianAktif,
    required this.jadwalHariIni,
    required this.jadwalUjian,
    required this.jadwalMingguan,
  });

  factory JadwalDetailAnakModel.fromJson(Map<String, dynamic> json) {
    final listHariIni = json['jadwal_hari_ini'] as List<dynamic>? ?? [];
    final listUjian = json['jadwal_ujian'] as List<dynamic>? ?? [];
    final listMingguan =
        (json['jadwal_mingguan'] ?? json['jadwal']) as List<dynamic>? ?? [];
    final ujianAktifRaw = json['ujian_aktif'];

    return JadwalDetailAnakModel(
      ruangan: json['ruangan']?.toString() ?? '-',
      hariIni: json['hari_ini']?.toString() ?? 'Hari Ini',
      tanggalHariIni: json['tanggal_hari_ini']?.toString() ?? '',
      tanggalFormatted: json['tanggal_formatted']?.toString() ?? '',
      isLibur: json['is_libur'] == true,
      keteranganLibur: json['keterangan_libur']?.toString(),
      isUjian: json['is_ujian'] == true,
      isMasaUjian:
          json['is_masa_ujian'] == true ||
          json['is_ujian'] == true ||
          listUjian.isNotEmpty,
      namaUjian: json['nama_ujian']?.toString(),
      ujianAktif: ujianAktifRaw is Map
          ? UjianAktifInfoModel.fromJson(
              Map<String, dynamic>.from(ujianAktifRaw),
            )
          : null,
      jadwalHariIni: listHariIni
          .map((e) => JadwalItemModel.fromJson(e))
          .toList(),
      jadwalUjian: listUjian
          .map(
            (e) =>
                JadwalUjianItemModel.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      jadwalMingguan: listMingguan
          .map((e) => JadwalItemModel.fromJson(e))
          .toList(),
    );
  }
}
