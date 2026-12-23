class BulanHijriyahOption {
  final int id;
  final String namaBulan;

  BulanHijriyahOption({required this.id, required this.namaBulan});

  factory BulanHijriyahOption.fromJson(Map<String, dynamic> json) {
    return BulanHijriyahOption(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      namaBulan: json['nama_bulan']?.toString() ?? '-',
    );
  }
}

class RekapPoinMuridItem {
  final int muridId;
  final String nama;
  final String nism;
  final String jenisKelamin;
  final String? foto;
  final String wali;
  final int totalKasus;
  final double totalPoin;
  final String statusKedisiplinan;

  RekapPoinMuridItem({
    required this.muridId,
    required this.nama,
    required this.nism,
    required this.jenisKelamin,
    this.foto,
    required this.wali,
    required this.totalKasus,
    required this.totalPoin,
    required this.statusKedisiplinan,
  });

  String get formattedPoin => totalPoin == totalPoin.roundToDouble()
      ? '${totalPoin.toInt()}'
      : totalPoin.toStringAsFixed(1);

  factory RekapPoinMuridItem.fromJson(Map<String, dynamic> json) {
    return RekapPoinMuridItem(
      muridId: json['murid_id'] is int
          ? json['murid_id']
          : int.tryParse('${json['murid_id']}') ?? 0,
      nama: json['nama']?.toString() ?? '-',
      nism: json['nism']?.toString() ?? '-',
      jenisKelamin: json['jenis_kelamin']?.toString() ?? 'L',
      foto: json['foto']?.toString(),
      wali: json['wali']?.toString() ?? '-',
      totalKasus: json['total_kasus'] is int
          ? json['total_kasus']
          : int.tryParse('${json['total_kasus']}') ?? 0,
      totalPoin: double.tryParse('${json['total_poin'] ?? 0}') ?? 0.0,
      statusKedisiplinan: json['status_kedisiplinan']?.toString() ?? 'Disiplin',
    );
  }
}

class RiwayatPelanggaranItem {
  final int id;
  final int muridId;
  final String namaMurid;
  final String nism;
  final String tanggal;
  final String? hariTanggal;
  final String namaPelanggaran;
  final String kategori;
  final double poin;
  final String keterangan;
  final String pencatat;

  RiwayatPelanggaranItem({
    required this.id,
    required this.muridId,
    required this.namaMurid,
    required this.nism,
    required this.tanggal,
    this.hariTanggal,
    required this.namaPelanggaran,
    required this.kategori,
    required this.poin,
    required this.keterangan,
    required this.pencatat,
  });

  String get formattedPoin => poin == poin.roundToDouble()
      ? '${poin.toInt()}'
      : poin.toStringAsFixed(1);

  factory RiwayatPelanggaranItem.fromJson(Map<String, dynamic> json) {
    return RiwayatPelanggaranItem(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      muridId: json['murid_id'] is int
          ? json['murid_id']
          : int.tryParse('${json['murid_id']}') ?? 0,
      namaMurid: json['nama_murid']?.toString() ?? '-',
      nism: json['nism']?.toString() ?? '-',
      tanggal: json['tanggal']?.toString() ?? '-',
      hariTanggal: json['hari_tanggal']?.toString(),
      namaPelanggaran: json['nama_pelanggaran']?.toString() ?? '-',
      kategori: json['kategori']?.toString() ?? 'Ringan',
      poin: double.tryParse('${json['poin'] ?? 0}') ?? 0.0,
      keterangan: json['keterangan']?.toString() ?? '-',
      pencatat: json['pencatat']?.toString() ?? 'Ustadz',
    );
  }
}

class LaporanPelanggaranModel {
  final int ruanganId;
  final String namaRuangan;
  final String levelNama;
  final String tahunPelajaran;
  final int totalMurid;
  final int totalKasus;
  final double totalPoin;
  final int kasusRingan;
  final int kasusSedang;
  final int kasusBerat;
  final List<BulanHijriyahOption> bulanHijriyahList;
  final List<RekapPoinMuridItem> rekapMurid;
  final List<RiwayatPelanggaranItem> riwayatLog;

  LaporanPelanggaranModel({
    required this.ruanganId,
    required this.namaRuangan,
    required this.levelNama,
    required this.tahunPelajaran,
    required this.totalMurid,
    required this.totalKasus,
    required this.totalPoin,
    required this.kasusRingan,
    required this.kasusSedang,
    required this.kasusBerat,
    required this.bulanHijriyahList,
    required this.rekapMurid,
    required this.riwayatLog,
  });

  String get formattedTotalPoin => totalPoin == totalPoin.roundToDouble()
      ? '${totalPoin.toInt()}'
      : totalPoin.toStringAsFixed(1);

  int get jumlahMuridTercatat =>
      rekapMurid.where((m) => m.totalKasus > 0).length;

  factory LaporanPelanggaranModel.fromJson(Map<String, dynamic> json) {
    final rawBulan = json['bulan_hijriyah_list'] as List<dynamic>? ?? [];
    final rawRekap = json['rekap_murid'] as List<dynamic>? ?? [];
    final rawLog = json['riwayat_log'] as List<dynamic>? ?? [];

    return LaporanPelanggaranModel(
      ruanganId: json['ruangan_id'] is int
          ? json['ruangan_id']
          : int.tryParse('${json['ruangan_id']}') ?? 0,
      namaRuangan: json['nama_ruangan']?.toString() ?? '-',
      levelNama: json['level_nama']?.toString() ?? '-',
      tahunPelajaran: json['tahun_pelajaran']?.toString() ?? 'Tahun Aktif',
      totalMurid: json['total_murid'] is int
          ? json['total_murid']
          : int.tryParse('${json['total_murid']}') ?? 0,
      totalKasus: json['total_kasus'] is int
          ? json['total_kasus']
          : int.tryParse('${json['total_kasus']}') ?? 0,
      totalPoin: double.tryParse('${json['total_poin'] ?? 0}') ?? 0.0,
      kasusRingan: json['kasus_ringan'] is int
          ? json['kasus_ringan']
          : int.tryParse('${json['kasus_ringan']}') ?? 0,
      kasusSedang: json['kasus_sedang'] is int
          ? json['kasus_sedang']
          : int.tryParse('${json['kasus_sedang']}') ?? 0,
      kasusBerat: json['kasus_berat'] is int
          ? json['kasus_berat']
          : int.tryParse('${json['kasus_berat']}') ?? 0,
      bulanHijriyahList: rawBulan
          .map((e) => BulanHijriyahOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      rekapMurid: rawRekap
          .map((e) => RekapPoinMuridItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      riwayatLog: rawLog
          .map(
            (e) => RiwayatPelanggaranItem.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}
