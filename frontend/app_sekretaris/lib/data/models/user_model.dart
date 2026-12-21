import '../../core/network/api_client.dart';

class UserModel {
  final int id;
  final int? muridId;
  final String? nism;
  final String name;
  final String? email;
  final String? username;
  final String? noHp;
  final String role;
  final List<String> roles;
  final String? photo;
  final String tahunPelajaran;
  final int? tahunPelajaranId;
  final bool isSekretaris;
  final int? sekretarisRuanganId;
  final int? ruanganSekretarisId;
  final String? ruanganSekretaris;
  final String? levelSekretaris;
  final String? kodeWarnaTingkat;
  final String? waliRuanganNama;

  UserModel({
    required this.id,
    this.muridId,
    this.nism,
    required this.name,
    this.email,
    this.username,
    this.noHp,
    required this.role,
    this.roles = const [],
    this.photo,
    required this.tahunPelajaran,
    this.tahunPelajaranId,
    this.isSekretaris = true,
    this.sekretarisRuanganId,
    this.ruanganSekretarisId,
    this.ruanganSekretaris,
    this.levelSekretaris,
    this.kodeWarnaTingkat,
    this.waliRuanganNama,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['roles'];
    final rolesList = rawRoles is List
        ? rawRoles.map((e) => e.toString()).toList()
        : <String>[];

    return UserModel(
      id: json['id'] ?? json['user_id'] ?? 0,
      muridId: json['murid_id'],
      nism: json['nism']?.toString(),
      name: json['name'] ?? json['nama_lengkap'] ?? 'Sekretaris',
      email: json['email'],
      username: json['username'],
      noHp: (json['no_hp'] ?? json['no_hp_sekretaris'])?.toString(),
      role: json['role'] ?? 'sekretaris',
      roles: rolesList,
      photo: ApiClient.resolveImageUrl(json['photo'] ?? json['foto']),
      tahunPelajaran: json['tahun_pelajaran'] ?? '1447/1448 H | 2026/2027 M',
      tahunPelajaranId: json['tahun_pelajaran_id'],
      isSekretaris: json['is_sekretaris'] ?? true,
      sekretarisRuanganId: json['sekretaris_ruangan_id'],
      ruanganSekretarisId:
          json['ruangan_sekretaris_id'] ?? json['ruangan_wali_id'],
      ruanganSekretaris: json['ruangan_sekretaris'] ?? json['ruangan_wali'],
      levelSekretaris: json['level_sekretaris'],
      kodeWarnaTingkat: json['kode_warna_tingkat'],
      waliRuanganNama: json['wali_ruangan_nama'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'murid_id': muridId,
      'nism': nism,
      'name': name,
      'email': email,
      'username': username,
      'no_hp': noHp,
      'role': role,
      'roles': roles,
      'photo': photo,
      'tahun_pelajaran': tahunPelajaran,
      'tahun_pelajaran_id': tahunPelajaranId,
      'is_sekretaris': isSekretaris,
      'sekretaris_ruangan_id': sekretarisRuanganId,
      'ruangan_sekretaris_id': ruanganSekretarisId,
      'ruangan_sekretaris': ruanganSekretaris,
      'level_sekretaris': levelSekretaris,
      'kode_warna_tingkat': kodeWarnaTingkat,
      'wali_ruangan_nama': waliRuanganNama,
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? username,
    String? noHp,
    String? photo,
    bool setPhotoNull = false,
  }) {
    final String? nextPhoto = setPhotoNull ? null : (photo ?? this.photo);
    return UserModel(
      id: id,
      muridId: muridId,
      nism: nism,
      name: name ?? this.name,
      email: email ?? this.email,
      username: username ?? this.username,
      noHp: noHp ?? this.noHp,
      role: role,
      roles: roles,
      photo: nextPhoto,
      tahunPelajaran: tahunPelajaran,
      tahunPelajaranId: tahunPelajaranId,
      isSekretaris: isSekretaris,
      sekretarisRuanganId: sekretarisRuanganId,
      ruanganSekretarisId: ruanganSekretarisId,
      ruanganSekretaris: ruanganSekretaris,
      levelSekretaris: levelSekretaris,
      kodeWarnaTingkat: kodeWarnaTingkat,
      waliRuanganNama: waliRuanganNama,
    );
  }
}

class PengaturanKasModel {
  final int ruanganId;
  final String namaRuangan;
  final int nominalLaki;
  final int nominalPerempuan;

  PengaturanKasModel({
    required this.ruanganId,
    required this.namaRuangan,
    required this.nominalLaki,
    required this.nominalPerempuan,
  });

  factory PengaturanKasModel.fromJson(Map<String, dynamic> json) {
    return PengaturanKasModel(
      ruanganId: json['ruangan_id'] ?? 0,
      namaRuangan: json['nama_ruangan'] ?? 'Kelas Binaan',
      nominalLaki: json['nominal_laki'] ?? 0,
      nominalPerempuan: json['nominal_perempuan'] ?? 0,
    );
  }
}
