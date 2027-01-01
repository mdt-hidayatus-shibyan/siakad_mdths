import '../../core/utils/jam_order_helper.dart';
import 'presensi_model.dart';

class BadalRuanganItem {
  final int id;
  final String namaRuangan;
  final String level;
  final int urutanLevel;
  final String waliKelas;
  final int? waliKelasId;
  final int totalMurid;

  BadalRuanganItem({
    required this.id,
    required this.namaRuangan,
    required this.level,
    this.urutanLevel = 999,
    required this.waliKelas,
    this.waliKelasId,
    required this.totalMurid,
  });

  factory BadalRuanganItem.fromJson(Map<String, dynamic> json) {
    return BadalRuanganItem(
      id: json['id'] ?? 0,
      namaRuangan: json['nama_ruangan'] ?? '',
      level: json['level'] ?? '-',
      urutanLevel: json['urutan_level'] ?? 999,
      waliKelas: json['wali_kelas'] ?? 'Belum Diatur',
      waliKelasId: json['wali_kelas_id'],
      totalMurid: json['total_murid'] ?? 0,
    );
  }
}

class BadalJadwalItem {
  final int jadwalId;
  final bool isEvent;
  final int? kalendarPendidikanId;
  final int? ruanganId;
  final String? sesi;
  final String jamKe;
  final String jam;
  final String mapel;
  final String guruPengampu;
  final int? guruUtamaId;
  final bool isPengampuAsli;
  final bool isBebasKbm;
  final String? keteranganBebasKbm;

  // Status Presensi Ustadz
  final String ustadzStatus;
  final String? ustadzKeterangan;
  final int? ustadzPenggantiId;
  final String? ustadzPenggantiNama;
  final bool isSayaPengganti;

  // Status Presensi Murid
  final bool sudahAbsenMurid;
  final int totalMurid;
  final int totalTerisi;
  final int totalHadir;
  final int totalIzin;
  final int totalSakit;
  final int totalAlpha;
  final int totalDispensasi;

  BadalJadwalItem({
    required this.jadwalId,
    this.isEvent = false,
    this.kalendarPendidikanId,
    this.ruanganId,
    this.sesi,
    required this.jamKe,
    required this.jam,
    required this.mapel,
    required this.guruPengampu,
    this.guruUtamaId,
    required this.isPengampuAsli,
    this.isBebasKbm = false,
    this.keteranganBebasKbm,
    required this.ustadzStatus,
    this.ustadzKeterangan,
    this.ustadzPenggantiId,
    this.ustadzPenggantiNama,
    required this.isSayaPengganti,
    required this.sudahAbsenMurid,
    required this.totalMurid,
    required this.totalTerisi,
    required this.totalHadir,
    required this.totalIzin,
    required this.totalSakit,
    required this.totalAlpha,
    required this.totalDispensasi,
  });

  factory BadalJadwalItem.fromJson(Map<String, dynamic> json) {
    return BadalJadwalItem(
      jadwalId: json['jadwal_id'] ?? 0,
      isEvent: json['is_event'] == true || json['is_event'] == 1,
      kalendarPendidikanId: json['kalendar_pendidikan_id'],
      ruanganId: json['ruangan_id'],
      sesi: json['sesi']?.toString(),
      jamKe: json['jam_ke']?.toString() ?? '',
      jam: json['jam'] ?? '',
      mapel: json['mapel'] ?? '',
      guruPengampu: json['guru_pengampu'] ?? 'Belum Diatur',
      guruUtamaId: json['guru_utama_id'],
      isPengampuAsli: json['is_pengampu_asli'] ?? false,
      isBebasKbm: json['is_bebas_kbm'] ?? false,
      keteranganBebasKbm: json['keterangan_bebas_kbm'],
      ustadzStatus: json['ustadz_status'] ?? 'Belum Absen',
      ustadzKeterangan: json['ustadz_keterangan'],
      ustadzPenggantiId: json['ustadz_pengganti_id'],
      ustadzPenggantiNama: json['ustadz_pengganti_nama'],
      isSayaPengganti: json['is_saya_pengganti'] ?? false,
      sudahAbsenMurid: json['sudah_absen_murid'] ?? false,
      totalMurid: json['total_murid'] ?? 0,
      totalTerisi: json['total_terisi'] ?? 0,
      totalHadir: json['total_hadir'] ?? 0,
      totalIzin: json['total_izin'] ?? 0,
      totalSakit: json['total_sakit'] ?? 0,
      totalAlpha: json['total_alpha'] ?? 0,
      totalDispensasi: json['total_dispensasi'] ?? 0,
    );
  }
}

class BadalJadwalResponse {
  final BadalRuanganItem? ruangan;
  final String tanggal;
  final String hari;
  final bool isLibur;
  final String? keteranganLibur;
  final bool isUjian;
  final bool isUjianImni;
  final String? namaUjian;
  final int? ujianId;
  final bool isEvent;
  final EventPresensiInfo? eventInfo;
  final List<BadalJadwalItem> data;

  BadalJadwalResponse({
    this.ruangan,
    required this.tanggal,
    required this.hari,
    required this.isLibur,
    this.keteranganLibur,
    required this.isUjian,
    this.isUjianImni = false,
    this.namaUjian,
    this.ujianId,
    this.isEvent = false,
    this.eventInfo,
    required this.data,
  });

  factory BadalJadwalResponse.fromJson(Map<String, dynamic> json) {
    final bool isEvent = json['is_event'] == true || json['is_event'] == 1;
    final rawList = json['data'] as List? ?? [];
    final list = rawList.map((e) => BadalJadwalItem.fromJson(e)).toList();
    list.sort((a, b) {
      if (isEvent || a.isEvent || b.isEvent) {
        const sesiOrder = {'pagi': 1, 'siang': 2, 'malam': 3, 'harian': 4};
        final sA = sesiOrder[(a.sesi ?? a.jamKe).toLowerCase()] ?? 9;
        final sB = sesiOrder[(b.sesi ?? b.jamKe).toLowerCase()] ?? 9;
        if (sA != sB) return sA.compareTo(sB);
        return a.mapel.toLowerCase().compareTo(b.mapel.toLowerCase());
      }
      final wA = JamOrderHelper.getWeight(a.jam, a.jamKe);
      final wB = JamOrderHelper.getWeight(b.jam, b.jamKe);
      if (wA != wB) return wA.compareTo(wB);
      return a.mapel.toLowerCase().compareTo(b.mapel.toLowerCase());
    });
    return BadalJadwalResponse(
      ruangan: json['ruangan'] != null
          ? BadalRuanganItem.fromJson(json['ruangan'])
          : null,
      tanggal: json['tanggal'] ?? '',
      hari: json['hari'] ?? '',
      isLibur: json['is_libur'] ?? false,
      keteranganLibur: json['keterangan_libur'],
      isUjian: json['is_ujian'] ?? false,
      isUjianImni: json['is_ujian_imni'] ?? false,
      namaUjian: json['nama_ujian'],
      ujianId: json['ujian_id'],
      isEvent: isEvent,
      eventInfo: json['event_info'] != null
          ? EventPresensiInfo.fromJson(json['event_info'])
          : null,
      data: list,
    );
  }
}
