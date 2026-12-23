class AnakModel {
  final int id;
  final String nism;
  final String? nisn;
  final String? nik;
  final String namaLengkap;
  final String? namaPanggilan;
  final String? jenisKelamin;
  final String? foto;
  final String? ruangan;
  final String? status;
  final String? statusHariIni;
  final String? tempatLahir;
  final String? tanggalLahir;
  final int? anakKe;
  final String? hubKel;
  final String? namaAyah;
  final String? statusAyah;
  final String? namaIbu;
  final String? statusIbu;
  final String? kampung;
  final String? alamat;
  final String? tahunMasuk;
  final String? levelMasuk;

  AnakModel({
    required this.id,
    required this.nism,
    this.nisn,
    this.nik,
    required this.namaLengkap,
    this.namaPanggilan,
    this.jenisKelamin,
    this.foto,
    this.ruangan,
    this.status,
    this.statusHariIni,
    this.tempatLahir,
    this.tanggalLahir,
    this.anakKe,
    this.hubKel,
    this.namaAyah,
    this.statusAyah,
    this.namaIbu,
    this.statusIbu,
    this.kampung,
    this.alamat,
    this.tahunMasuk,
    this.levelMasuk,
  });

  static String? _cleanString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  factory AnakModel.fromJson(Map<String, dynamic> json) {
    final rawAnakKe = json['anak_ke'];
    return AnakModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      nism: _cleanString(json['nism']) ?? '-',
      nisn: _cleanString(json['nisn']),
      nik: _cleanString(json['nik']),
      namaLengkap: _cleanString(json['nama_lengkap']) ?? '-',
      namaPanggilan: _cleanString(json['nama_panggilan']),
      jenisKelamin: _cleanString(json['jenis_kelamin']) ?? 'L',
      foto: _cleanString(json['foto']),
      ruangan: _cleanString(json['ruangan']) ?? '-',
      status: _cleanString(json['status']),
      statusHariIni: _cleanString(json['status_hari_ini']) ?? 'Belum Ada Sesi',
      tempatLahir: _cleanString(json['tempat_lahir']),
      tanggalLahir: _cleanString(json['tanggal_lahir']),
      anakKe: rawAnakKe is int ? rawAnakKe : int.tryParse('$rawAnakKe'),
      hubKel: _cleanString(json['hub_kel']),
      namaAyah: _cleanString(json['nama_ayah']),
      statusAyah: _cleanString(json['status_ayah']),
      namaIbu: _cleanString(json['nama_ibu']),
      statusIbu: _cleanString(json['status_ibu']),
      kampung: _cleanString(json['kampung']),
      alamat: _cleanString(json['alamat'] ?? json['alamat_detail']),
      tahunMasuk: _cleanString(json['tahun_masuk']),
      levelMasuk: _cleanString(json['level_masuk']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nism': nism,
      'nisn': nisn,
      'nik': nik,
      'nama_lengkap': namaLengkap,
      'nama_panggilan': namaPanggilan,
      'jenis_kelamin': jenisKelamin,
      'foto': foto,
      'ruangan': ruangan,
      'status': status,
      'status_hari_ini': statusHariIni,
      'tempat_lahir': tempatLahir,
      'tanggal_lahir': tanggalLahir,
      'anak_ke': anakKe,
      'hub_kel': hubKel,
      'nama_ayah': namaAyah,
      'status_ayah': statusAyah,
      'nama_ibu': namaIbu,
      'status_ibu': statusIbu,
      'kampung': kampung,
      'alamat': alamat,
      'tahun_masuk': tahunMasuk,
      'level_masuk': levelMasuk,
    };
  }
}
