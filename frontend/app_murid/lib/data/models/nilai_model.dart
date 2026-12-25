class NilaiMapelItem {
  final int id;
  final String mapel;
  final int kkm;
  final double nilaiAngka;
  final String nilaiHuruf;
  final bool isLulus;
  final String statusNilai; // 'published' | 'draft' | 'belum_diinput'
  final bool isPublished;
  final String catatan;
  final String? catatanKhusus;
  final String? diinputOleh;

  NilaiMapelItem({
    required this.id,
    required this.mapel,
    required this.kkm,
    required this.nilaiAngka,
    required this.nilaiHuruf,
    required this.isLulus,
    this.statusNilai = 'published',
    this.isPublished = true,
    required this.catatan,
    this.catatanKhusus,
    this.diinputOleh,
  });

  bool get isDraft => statusNilai == 'draft';
  bool get isBelumDiinput => statusNilai == 'belum_diinput';

  factory NilaiMapelItem.fromJson(Map<String, dynamic> json) {
    final rawKhusus = json['catatan_khusus']?.toString().trim();
    final rawPenginput = json['diinput_oleh']?.toString().trim();
    final rawStatus = json['status_nilai']?.toString().trim();
    final published = json['is_published'] is bool
        ? json['is_published'] as bool
        : (rawStatus == null || rawStatus == 'published');
    final statusNilai = (rawStatus != null && rawStatus.isNotEmpty)
        ? rawStatus
        : (published ? 'published' : 'belum_diinput');

    return NilaiMapelItem(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      mapel: json['mapel']?.toString() ?? 'Mata Pelajaran',
      kkm: json['kkm'] is int
          ? json['kkm']
          : int.tryParse('${json['kkm']}') ?? 55,
      nilaiAngka: json['nilai_angka'] != null
          ? double.tryParse('${json['nilai_angka']}') ?? 0.0
          : 0.0,
      nilaiHuruf: json['nilai_huruf']?.toString() ?? '-',
      isLulus: published && (json['is_lulus'] == true || json['is_lulus'] == 1),
      statusNilai: statusNilai,
      isPublished: published,
      catatan: json['catatan']?.toString() ?? '-',
      catatanKhusus: (rawKhusus != null && rawKhusus.isNotEmpty)
          ? rawKhusus
          : null,
      diinputOleh: (rawPenginput != null && rawPenginput.isNotEmpty)
          ? rawPenginput
          : null,
    );
  }
}

class UjianRaporItem {
  final int? ujianId;
  final String namaUjian;
  final String tipeUjian;
  final String semester;
  final String ruangan;
  final int totalMapel;
  final int mapelPublished;
  final int mapelDraft;
  final int mapelBelumDiinput;
  final double totalNilai;
  final double rataRata;
  final int? ranking;
  final int? totalMurid;
  final List<NilaiMapelItem> daftarNilai;

  UjianRaporItem({
    this.ujianId,
    required this.namaUjian,
    required this.tipeUjian,
    required this.semester,
    required this.ruangan,
    required this.totalMapel,
    required this.mapelPublished,
    required this.mapelDraft,
    required this.mapelBelumDiinput,
    required this.totalNilai,
    required this.rataRata,
    this.ranking,
    this.totalMurid,
    required this.daftarNilai,
  });

  bool get hasPublishedNilai => mapelPublished > 0;

  String get formattedTotalNilai {
    if (!hasPublishedNilai) return '-';
    return totalNilai == totalNilai.roundToDouble()
        ? '${totalNilai.toInt()}'
        : totalNilai.toStringAsFixed(2);
  }

  String get formattedRataRata =>
      hasPublishedNilai ? rataRata.toStringAsFixed(2) : '-';

  String get formattedRanking {
    if (!hasPublishedNilai || ranking == null || ranking! <= 0) return '-';
    if (totalMurid != null && totalMurid! > 0) {
      return '#$ranking / $totalMurid';
    }
    return '#$ranking';
  }

  factory UjianRaporItem.fromJson(Map<String, dynamic> json) {
    final rawNilai = json['daftar_nilai'] as List<dynamic>? ?? [];
    final parsedNilai = rawNilai
        .map((e) => NilaiMapelItem.fromJson(e as Map<String, dynamic>))
        .toList();
    final rawRank = json['ranking'] ?? json['peringkat'];
    final rawTotalMurid = json['total_murid'] ?? json['dari_jumlah_murid'];
    final publishedCount = json['mapel_published'] is int
        ? json['mapel_published'] as int
        : int.tryParse('${json['mapel_published']}') ??
              parsedNilai.where((n) => n.isPublished).length;
    final draftCount = json['mapel_draft'] is int
        ? json['mapel_draft'] as int
        : int.tryParse('${json['mapel_draft']}') ??
              parsedNilai.where((n) => n.isDraft).length;
    final belumCount = json['mapel_belum_diinput'] is int
        ? json['mapel_belum_diinput'] as int
        : int.tryParse('${json['mapel_belum_diinput']}') ??
              parsedNilai.where((n) => n.isBelumDiinput).length;

    return UjianRaporItem(
      ujianId: json['ujian_id'] is int
          ? json['ujian_id']
          : int.tryParse('${json['ujian_id']}'),
      namaUjian: json['nama_ujian']?.toString() ?? 'Ujian Madrasah',
      tipeUjian: json['tipe_ujian']?.toString() ?? 'IMDA',
      semester: json['semester']?.toString() ?? 'Semester Aktif',
      ruangan: json['ruangan']?.toString() ?? '-',
      totalMapel: json['total_mapel'] is int
          ? json['total_mapel']
          : int.tryParse('${json['total_mapel']}') ?? parsedNilai.length,
      mapelPublished: publishedCount,
      mapelDraft: draftCount,
      mapelBelumDiinput: belumCount,
      totalNilai: json['total_nilai'] != null
          ? double.tryParse('${json['total_nilai']}') ?? 0.0
          : 0.0,
      rataRata: json['rata_rata'] != null
          ? double.tryParse('${json['rata_rata']}') ?? 0.0
          : 0.0,
      ranking: rawRank is int ? rawRank : int.tryParse('$rawRank'),
      totalMurid: rawTotalMurid is int
          ? rawTotalMurid
          : int.tryParse('$rawTotalMurid'),
      daftarNilai: parsedNilai,
    );
  }
}

class RekapNilaiAnakModel {
  final List<UjianRaporItem> daftarUjian;

  RekapNilaiAnakModel({required this.daftarUjian});

  factory RekapNilaiAnakModel.fromJson(Map<String, dynamic> json) {
    final rawUjian = json['daftar_ujian'] as List<dynamic>? ?? [];
    return RekapNilaiAnakModel(
      daftarUjian: rawUjian
          .map((e) => UjianRaporItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
