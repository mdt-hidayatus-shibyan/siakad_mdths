import '../../core/utils/jam_order_helper.dart';
import 'presensi_model.dart';

class DashboardModel {
  final bool isLiburHariIni;
  final String? keteranganLiburHariIni;
  final bool isEventHariIni;
  final EventPresensiInfo? eventInfoHariIni;
  final bool canInputPresensiMurid;
  final bool isUjianHariIni;
  final bool isUjianImniHariIni;
  final String? namaUjianHariIni;
  final int? ujianIdHariIni;
  final bool hasActiveImniHariIni;
  final int totalJadwalMingguan;
  final int jadwalHariIni;
  final int presensiSelesaiHariIni;
  final int totalMuridWali;
  final List<JadwalHariIniItem> jadwalHariIniList;
  final List<JadwalUjianHariIniItem> jadwalUjianHariIniList;
  final List<PengumumanItem> pengumumanList;
  final PanitiaImniInfo? panitiaImni;

  DashboardModel({
    this.isLiburHariIni = false,
    this.keteranganLiburHariIni,
    this.isEventHariIni = false,
    this.eventInfoHariIni,
    this.canInputPresensiMurid = true,
    this.isUjianHariIni = false,
    this.isUjianImniHariIni = false,
    this.namaUjianHariIni,
    this.ujianIdHariIni,
    this.hasActiveImniHariIni = false,
    required this.totalJadwalMingguan,
    required this.jadwalHariIni,
    required this.presensiSelesaiHariIni,
    required this.totalMuridWali,
    required this.jadwalHariIniList,
    this.jadwalUjianHariIniList = const [],
    required this.pengumumanList,
    this.panitiaImni,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    final stats = json['statistik'] ?? {};
    final rawJadwal = json['jadwal_hari_ini'] as List? ?? [];
    final rawJadwalUjian = json['jadwal_ujian_hari_ini'] as List? ?? [];
    final rawPengumuman = json['pengumuman'] as List? ?? [];
    final rawPanitia = json['panitia_imni'];
    final bool isEventHariIni = json['is_event_hari_ini'] ?? false;
    final rawEventInfo = json['event_info_hari_ini'];

    return DashboardModel(
      isLiburHariIni: json['is_libur_hari_ini'] ?? false,
      keteranganLiburHariIni: json['keterangan_libur_hari_ini'],
      isEventHariIni: isEventHariIni,
      eventInfoHariIni: rawEventInfo != null
          ? EventPresensiInfo.fromJson(rawEventInfo)
          : null,
      canInputPresensiMurid: json['can_input_presensi_murid'] ?? true,
      isUjianHariIni: json['is_ujian_hari_ini'] ?? false,
      isUjianImniHariIni: json['is_ujian_imni_hari_ini'] ?? false,
      namaUjianHariIni: json['nama_ujian_hari_ini'],
      ujianIdHariIni: json['ujian_id_hari_ini'],
      hasActiveImniHariIni: json['has_active_imni_hari_ini'] ?? false,
      totalJadwalMingguan: stats['total_jadwal_mingguan'] ?? 0,
      jadwalHariIni: stats['jadwal_hari_ini'] ?? 0,
      presensiSelesaiHariIni: stats['presensi_selesai_hari_ini'] ?? 0,
      totalMuridWali: stats['total_murid_wali'] ?? 0,
      jadwalHariIniList: (rawJadwal
          .map((e) => JadwalHariIniItem.fromJson(e))
          .toList())
        ..sort((a, b) {
          if (isEventHariIni || a.isEvent || b.isEvent) {
            const sesiOrder = {'pagi': 1, 'siang': 2, 'malam': 3, 'harian': 4};
            final sA = sesiOrder[(a.sesi ?? a.jamKe).toLowerCase()] ?? 9;
            final sB = sesiOrder[(b.sesi ?? b.jamKe).toLowerCase()] ?? 9;
            if (sA != sB) return sA.compareTo(sB);
            return a.kelas.toLowerCase().compareTo(b.kelas.toLowerCase());
          }
          final wA = JamOrderHelper.getWeight(a.jam, a.jamKe);
          final wB = JamOrderHelper.getWeight(b.jam, b.jamKe);
          if (wA != wB) return wA.compareTo(wB);
          return a.kelas.toLowerCase().compareTo(b.kelas.toLowerCase());
        }),
      jadwalUjianHariIniList: rawJadwalUjian
          .map((e) => JadwalUjianHariIniItem.fromJson(e))
          .toList(),
      pengumumanList: rawPengumuman
          .map((e) => PengumumanItem.fromJson(e))
          .toList(),
      panitiaImni: rawPanitia != null ? PanitiaImniInfo.fromJson(rawPanitia) : null,
    );
  }
}

class JadwalUjianHariIniItem {
  final int id;
  final int ujianId;
  final String namaUjian;
  final String tipeUjian;
  final bool isUjianImni;
  final int? mataPelajaranId;
  final String namaMapel;
  final int ruanganId;
  final int? ruanganImniId;
  final String namaRuangan;
  final String namaLevel;
  final String waktuMulai;
  final String waktuSelesai;
  final String jam;
  final bool sudahAbsen;
  final String? statusPengawas;
  final String peranPengawas;

  JadwalUjianHariIniItem({
    required this.id,
    required this.ujianId,
    required this.namaUjian,
    required this.tipeUjian,
    this.isUjianImni = false,
    this.mataPelajaranId,
    required this.namaMapel,
    required this.ruanganId,
    this.ruanganImniId,
    required this.namaRuangan,
    required this.namaLevel,
    required this.waktuMulai,
    required this.waktuSelesai,
    required this.jam,
    this.sudahAbsen = false,
    this.statusPengawas,
    this.peranPengawas = 'Pengawas Ujian',
  });

  factory JadwalUjianHariIniItem.fromJson(Map<String, dynamic> json) {
    return JadwalUjianHariIniItem(
      id: json['id'] ?? 0,
      ujianId: json['ujian_id'] ?? 0,
      namaUjian: json['nama_ujian'] ?? 'Ujian Madrasah',
      tipeUjian: json['tipe_ujian'] ?? 'Ujian',
      isUjianImni: json['is_ujian_imni'] ?? false,
      mataPelajaranId: json['mata_pelajaran_id'],
      namaMapel: json['nama_mapel'] ?? 'Mata Pelajaran',
      ruanganId: json['ruangan_id'] ?? 0,
      ruanganImniId: json['ruangan_imni_id'],
      namaRuangan: json['nama_ruangan'] ?? '-',
      namaLevel: json['nama_level'] ?? '-',
      waktuMulai: json['waktu_mulai'] ?? '07:30',
      waktuSelesai: json['waktu_selesai'] ?? '09:00',
      jam: json['jam'] ?? '-',
      sudahAbsen: json['sudah_absen'] ?? false,
      statusPengawas: json['status_pengawas'],
      peranPengawas: json['peran_pengawas'] ?? 'Pengawas Ujian',
    );
  }
}

class PanitiaImniInfo {
  final bool isPanitia;
  final String? jabatan;
  final String? noSk;
  final String? keterangan;
  final String? tahunPelajaran;

  PanitiaImniInfo({
    required this.isPanitia,
    this.jabatan,
    this.noSk,
    this.keterangan,
    this.tahunPelajaran,
  });

  factory PanitiaImniInfo.fromJson(Map<String, dynamic> json) {
    return PanitiaImniInfo(
      isPanitia: json['is_panitia'] ?? false,
      jabatan: json['jabatan'],
      noSk: json['no_sk'],
      keterangan: json['keterangan'],
      tahunPelajaran: json['tahun_pelajaran'],
    );
  }
}

class JadwalHariIniItem {
  final int id;
  final String jamKe;
  final String jam;
  final String mapel;
  final String kelas;
  final String? guru;
  final bool isUtama;
  final String peran;
  final bool isTeamTeaching;
  final bool sudahAbsen; // backward compatibility
  final bool sudahAbsenMurid;
  final bool canAbsenMurid;
  final bool sudahAbsenUstadz;
  final String statusPresensiUstadz;
  final bool isBebasKbm;
  final String? keteranganBebasKbm;
  final bool isUjian;
  final bool isUjianImni;
  final String? namaUjian;
  final int? ujianId;
  final bool isEvent;
  final int? kalendarPendidikanId;
  final String? sesi;
  final String? namaKegiatan;
  final String? kategoriKegiatan;
  final String? tipePresensi;
  final int? ruanganId;
  final int hadirCount;
  final int sakitCount;
  final int izinCount;
  final int alphaCount;

  JadwalHariIniItem({
    required this.id,
    required this.jamKe,
    required this.jam,
    required this.mapel,
    required this.kelas,
    this.guru,
    this.isUtama = true,
    this.peran = 'Guru Utama',
    this.isTeamTeaching = false,
    required this.sudahAbsen,
    this.sudahAbsenMurid = false,
    this.canAbsenMurid = true,
    this.sudahAbsenUstadz = false,
    this.statusPresensiUstadz = 'Belum Absen',
    this.isBebasKbm = false,
    this.keteranganBebasKbm,
    this.isUjian = false,
    this.isUjianImni = false,
    this.namaUjian,
    this.ujianId,
    this.isEvent = false,
    this.kalendarPendidikanId,
    this.sesi,
    this.namaKegiatan,
    this.kategoriKegiatan,
    this.tipePresensi,
    this.ruanganId,
    this.hadirCount = 0,
    this.sakitCount = 0,
    this.izinCount = 0,
    this.alphaCount = 0,
  });

  factory JadwalHariIniItem.fromJson(Map<String, dynamic> json) {
    final bool muridAbsen =
        json['sudah_absen_murid'] ?? json['sudah_absen'] ?? false;
    final bool ustadzAbsen = json['sudah_absen_ustadz'] ?? false;

    return JadwalHariIniItem(
      id: json['id'] ?? 0,
      jamKe: json['jam_ke']?.toString() ?? '',
      jam: json['jam'] ?? '',
      mapel: json['mapel'] ?? '',
      kelas: json['kelas'] ?? '',
      guru: json['guru'],
      isUtama: json['is_utama'] ?? true,
      peran:
          json['peran'] ??
          (json['is_utama'] == false ? 'Guru Pendamping' : 'Guru Utama'),
      isTeamTeaching: json['is_team_teaching'] ?? false,
      sudahAbsen: muridAbsen,
      sudahAbsenMurid: muridAbsen,
      canAbsenMurid: json['can_absen_murid'] ?? true,
      sudahAbsenUstadz: ustadzAbsen,
      statusPresensiUstadz:
          json['status_presensi_ustadz'] ??
          (ustadzAbsen ? 'Hadir' : 'Belum Absen'),
      isBebasKbm: json['is_bebas_kbm'] ?? false,
      keteranganBebasKbm: json['keterangan_bebas_kbm'],
      isUjian: json['is_ujian'] ?? false,
      isUjianImni: json['is_ujian_imni'] ?? false,
      namaUjian: json['nama_ujian'],
      ujianId: json['ujian_id'],
      isEvent: json['is_event'] ?? false,
      kalendarPendidikanId: json['kalendar_pendidikan_id'],
      sesi: json['sesi']?.toString(),
      namaKegiatan: json['nama_kegiatan'],
      kategoriKegiatan: json['kategori_kegiatan'],
      tipePresensi: json['tipe_presensi'],
      ruanganId: json['ruangan_id'],
      hadirCount: json['hadir_count'] ?? 0,
      sakitCount: json['sakit_count'] ?? 0,
      izinCount: json['izin_count'] ?? 0,
      alphaCount: json['alpha_count'] ?? 0,
    );
  }
}

class PengumumanItem {
  final int id;
  final String judul;
  final String konten;
  final String? kontenHtml;
  final String tipe;
  final String status;
  final String targetAudience;
  final String penulis;
  final String? periodeBerlaku;
  final String tanggalMulai;
  final String? createdAtFormat;
  final String? lampiranPdfUrl;
  final String? namaFilePdf;

  PengumumanItem({
    required this.id,
    required this.judul,
    required this.konten,
    this.kontenHtml,
    required this.tipe,
    this.status = 'Terbit',
    this.targetAudience = 'Semua',
    this.penulis = 'Administrator',
    this.periodeBerlaku,
    required this.tanggalMulai,
    this.createdAtFormat,
    this.lampiranPdfUrl,
    this.namaFilePdf,
  });

  factory PengumumanItem.fromJson(Map<String, dynamic> json) {
    return PengumumanItem(
      id: json['id'] ?? 0,
      judul: json['judul'] ?? json['nama_pengumuman'] ?? '',
      konten: json['konten'] ?? json['isi'] ?? '',
      kontenHtml: json['konten_html'],
      tipe: json['tipe'] ?? json['kategori'] ?? 'Informasi',
      status: json['status'] ?? 'Terbit',
      targetAudience: json['target_audience'] ?? 'Semua',
      penulis: json['penulis'] ?? 'Administrator',
      periodeBerlaku: json['periode_berlaku'],
      tanggalMulai: json['tanggal_mulai'] ?? json['created_at'] ?? '',
      createdAtFormat: json['created_at_format'],
      lampiranPdfUrl: json['lampiran_pdf_url'],
      namaFilePdf: json['nama_file_pdf'],
    );
  }
}

class KalendarPendidikanItem {
  final int id;
  final String namaKegiatan;
  final String tanggalMulai;
  final String? tanggalSelesai;
  final String? keterangan;
  final String? tipe;

  KalendarPendidikanItem({
    required this.id,
    required this.namaKegiatan,
    required this.tanggalMulai,
    this.tanggalSelesai,
    this.keterangan,
    this.tipe,
  });

  factory KalendarPendidikanItem.fromJson(Map<String, dynamic> json) {
    return KalendarPendidikanItem(
      id: json['id'] ?? 0,
      namaKegiatan:
          json['nama_kegiatan'] ?? json['kegiatan'] ?? json['judul'] ?? '',
      tanggalMulai: json['tanggal_mulai'] ?? '',
      tanggalSelesai: json['tanggal_selesai'],
      keterangan: json['keterangan'],
      tipe: json['tipe'] ?? json['kategori'] ?? 'Akademik',
    );
  }
}
