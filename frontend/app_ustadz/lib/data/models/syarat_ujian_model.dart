import 'presensi_ujian_model.dart';

class MuridSyaratUjianItem {
  final int muridId;
  final String nism;
  final String nama;
  final String jenisKelamin;
  final bool isLocked;
  final String? lockReason;
  final bool hasDispensasi;
  final String? alasanDispensasi;
  final String? dispensasiOleh;
  final String statusSyarat; // 'Lunas', 'Dispensasi', 'Terkunci'
  final bool hasDetailTagihan;
  final bool imdaTerbit;
  final bool imdaLunas;
  final String imdaLabel;
  final String imdaStatus;
  final int tunggakanImdaNominal;
  final bool sppTerbit;
  final bool sppMenunggak;
  final int tunggakanSppNominal;
  final int tunggakanSppBulanCount;
  final List<String> tunggakanSppBulan;

  int get totalTunggakanNominal => tunggakanSppNominal + tunggakanImdaNominal;
  bool get hasPublishedTunggakanBreakdown =>
      hasDetailTagihan && (sppTerbit || imdaTerbit);

  MuridSyaratUjianItem({
    required this.muridId,
    required this.nism,
    required this.nama,
    required this.jenisKelamin,
    required this.isLocked,
    this.lockReason,
    required this.hasDispensasi,
    this.alasanDispensasi,
    this.dispensasiOleh,
    required this.statusSyarat,
    this.hasDetailTagihan = false,
    this.imdaTerbit = true,
    this.imdaLunas = true,
    this.imdaLabel = 'IMDA',
    this.imdaStatus = 'Lunas',
    this.tunggakanImdaNominal = 0,
    this.sppTerbit = true,
    this.sppMenunggak = false,
    this.tunggakanSppNominal = 0,
    this.tunggakanSppBulanCount = 0,
    this.tunggakanSppBulan = const [],
  });

  factory MuridSyaratUjianItem.fromJson(Map<String, dynamic> json) {
    final isLocked = json['is_locked'] ?? false;
    final hasDetail =
        json.containsKey('imda_lunas') ||
        json.containsKey('tunggakan_spp_nominal');
    final imdaStatus =
        json['imda_status'] ?? (isLocked ? 'Belum Lunas' : 'Lunas');
    final imdaTerbit =
        json['imda_terbit'] ?? (imdaStatus != 'Belum Terbit');

    return MuridSyaratUjianItem(
      muridId: json['murid_id'] ?? 0,
      nism: json['nism'] ?? '-',
      nama: json['nama'] ?? '',
      jenisKelamin: json['jenis_kelamin'] ?? 'L',
      isLocked: isLocked,
      lockReason: json['lock_reason'],
      hasDispensasi: json['has_dispensasi'] ?? false,
      alasanDispensasi: json['alasan_dispensasi'],
      dispensasiOleh: json['dispensasi_oleh'],
      statusSyarat:
          json['status_syarat'] ?? (isLocked ? 'Terkunci' : 'Lunas'),
      hasDetailTagihan: hasDetail,
      imdaTerbit: imdaTerbit,
      imdaLunas: json['imda_lunas'] ?? !isLocked,
      imdaLabel: json['imda_label'] ?? 'IMDA',
      imdaStatus: imdaStatus,
      tunggakanImdaNominal: (json['tunggakan_imda_nominal'] as num?)?.toInt() ?? 0,
      sppTerbit: json['spp_terbit'] ?? true,
      sppMenunggak: json['spp_menunggak'] ?? false,
      tunggakanSppNominal: (json['tunggakan_spp_nominal'] as num?)?.toInt() ?? 0,
      tunggakanSppBulanCount:
          (json['tunggakan_spp_bulan_count'] as num?)?.toInt() ?? 0,
      tunggakanSppBulan:
          (json['tunggakan_spp_bulan'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }
}

class SyaratUjianSummary {
  final int total;
  final int lunas;
  final int dispensasi;
  final int terkunci;

  SyaratUjianSummary({
    this.total = 0,
    this.lunas = 0,
    this.dispensasi = 0,
    this.terkunci = 0,
  });

  factory SyaratUjianSummary.fromJson(Map<String, dynamic> json) {
    return SyaratUjianSummary(
      total: json['total'] ?? 0,
      lunas: json['lunas'] ?? 0,
      dispensasi: json['dispensasi'] ?? 0,
      terkunci: json['terkunci'] ?? 0,
    );
  }
}

class SyaratUjianDataResponse {
  final List<RuanganOptionItem> daftarRuangan;
  final int? selectedRuanganId;
  final String selectedRuanganNama;
  final String namaLevel;
  final bool isWaliRuangan;
  final String waliRuanganNama;
  final List<UjianOptionItem> daftarUjian;
  final int? selectedUjianId;
  final SyaratUjianSummary summary;
  final List<MuridSyaratUjianItem> muridList;

  SyaratUjianDataResponse({
    required this.daftarRuangan,
    this.selectedRuanganId,
    this.selectedRuanganNama = '',
    this.namaLevel = '',
    this.isWaliRuangan = false,
    this.waliRuanganNama = '-',
    required this.daftarUjian,
    this.selectedUjianId,
    required this.summary,
    required this.muridList,
  });

  factory SyaratUjianDataResponse.fromJson(Map<String, dynamic> json) {
    return SyaratUjianDataResponse(
      daftarRuangan:
          (json['daftar_ruangan'] as List<dynamic>?)
              ?.map(
                (e) => RuanganOptionItem.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      selectedRuanganId: json['selected_ruangan_id'],
      selectedRuanganNama: json['selected_ruangan_nama'] ?? '',
      namaLevel: json['nama_level'] ?? '',
      isWaliRuangan: json['is_wali_ruangan'] ?? false,
      waliRuanganNama: json['wali_ruangan_nama'] ?? '-',
      daftarUjian:
          (json['daftar_ujian'] as List<dynamic>?)
              ?.map((e) => UjianOptionItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      selectedUjianId: json['selected_ujian_id'],
      summary: json['summary'] != null
          ? SyaratUjianSummary.fromJson(json['summary'] as Map<String, dynamic>)
          : SyaratUjianSummary(),
      muridList:
          (json['murid_list'] as List<dynamic>?)
              ?.map(
                (e) => MuridSyaratUjianItem.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }
}
