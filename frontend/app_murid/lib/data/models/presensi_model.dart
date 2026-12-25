class RiwayatPresensiItem {
  final int id;
  final String tanggal;
  final String hari;
  final String mapel;
  final String status;
  final String? jamKe;
  final String? waktu;
  final String? ustadz;
  final bool isTerinput;
  final bool isUjian;
  final bool isKegiatan;
  final String? kategoriKegiatan;
  final String? keterangan;

  RiwayatPresensiItem({
    required this.id,
    required this.tanggal,
    required this.hari,
    required this.mapel,
    required this.status,
    this.jamKe,
    this.waktu,
    this.ustadz,
    this.isTerinput = true,
    this.isUjian = false,
    this.isKegiatan = false,
    this.kategoriKegiatan,
    this.keterangan,
  });

  factory RiwayatPresensiItem.fromJson(Map<String, dynamic> json) {
    final statusStr = json['status']?.toString() ?? 'Belum Diinput';
    return RiwayatPresensiItem(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      tanggal: json['tanggal']?.toString() ?? '-',
      hari: json['hari']?.toString() ?? '-',
      mapel: json['mapel']?.toString() ?? 'Pelajaran',
      status: statusStr,
      jamKe: json['jam_ke']?.toString(),
      waktu: json['waktu']?.toString(),
      ustadz: json['ustadz']?.toString(),
      isTerinput: json['is_terinput'] is bool
          ? json['is_terinput'] as bool
          : (statusStr != 'Belum Diinput' && statusStr != 'Bebas KBM'),
      isUjian: json['is_ujian'] == true,
      isKegiatan: json['is_kegiatan'] == true,
      kategoriKegiatan: json['kategori_kegiatan']?.toString(),
      keterangan: json['keterangan']?.toString(),
    );
  }
}

class RekapPresensiAnakModel {
  final int totalSesi;
  final double persentaseHadir;
  final int hadir;
  final int sakit;
  final int izin;
  final int alpha;
  final int dispensasi;
  final bool isLibur;
  final String? keteranganLibur;
  final bool isUjian;
  final String? namaUjian;
  final bool isKegiatan;
  final String? namaKegiatan;
  final String? kategoriKegiatan;
  final List<RiwayatPresensiItem> riwayat;

  RekapPresensiAnakModel({
    required this.totalSesi,
    required this.persentaseHadir,
    required this.hadir,
    required this.sakit,
    required this.izin,
    required this.alpha,
    required this.dispensasi,
    this.isLibur = false,
    this.keteranganLibur,
    this.isUjian = false,
    this.namaUjian,
    this.isKegiatan = false,
    this.namaKegiatan,
    this.kategoriKegiatan,
    required this.riwayat,
  });

  factory RekapPresensiAnakModel.fromJson(Map<String, dynamic> json) {
    final stats = json['statistik'] as Map<String, dynamic>? ?? {};
    final rincian = stats['rincian'] as Map<String, dynamic>? ?? {};
    final rawRiwayat = json['riwayat'] as List<dynamic>? ?? [];

    return RekapPresensiAnakModel(
      totalSesi: stats['total_sesi'] is int
          ? stats['total_sesi']
          : int.tryParse('${stats['total_sesi']}') ?? 0,
      persentaseHadir: stats['persentase_hadir'] != null
          ? double.tryParse('${stats['persentase_hadir']}') ?? 0.0
          : 0.0,
      hadir: rincian['hadir'] is int
          ? rincian['hadir']
          : int.tryParse('${rincian['hadir']}') ?? 0,
      sakit: rincian['sakit'] is int
          ? rincian['sakit']
          : int.tryParse('${rincian['sakit']}') ?? 0,
      izin: rincian['izin'] is int
          ? rincian['izin']
          : int.tryParse('${rincian['izin']}') ?? 0,
      alpha: rincian['alpha'] is int
          ? rincian['alpha']
          : int.tryParse('${rincian['alpha']}') ?? 0,
      dispensasi: rincian['dispensasi'] is int
          ? rincian['dispensasi']
          : int.tryParse('${rincian['dispensasi']}') ?? 0,
      isLibur: json['is_libur'] == true,
      keteranganLibur: json['keterangan_libur']?.toString(),
      isUjian: json['is_ujian'] == true,
      namaUjian: json['nama_ujian']?.toString(),
      isKegiatan: json['is_kegiatan'] == true,
      namaKegiatan: json['nama_kegiatan']?.toString(),
      kategoriKegiatan: json['kategori_kegiatan']?.toString(),
      riwayat: rawRiwayat
          .map((e) => RiwayatPresensiItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
