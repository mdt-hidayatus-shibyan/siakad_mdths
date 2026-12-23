import '../../core/network/api_client.dart';

class UserModel {
  final int id;
  final String name;
  final String? email;
  final String? username;
  final String? noHp;
  final String role;
  final List<String> roles;
  final String? photo;
  final String tahunPelajaran;
  final int? tahunPelajaranId;

  // Data Profil Wali Murid / Keluarga (app_murid)
  final bool isWaliMurid;
  final int? waliMuridId;
  final String noRegistrasi;
  final String noKk;
  final String namaKepalaKeluarga;
  final String? kepalaKeluarga;
  final String? alamat;
  final String? kampung;
  final int totalAnak;

  UserModel({
    required this.id,
    required this.name,
    this.email,
    this.username,
    this.noHp,
    required this.role,
    this.roles = const [],
    this.photo,
    required this.tahunPelajaran,
    this.tahunPelajaranId,
    this.isWaliMurid = true,
    this.waliMuridId,
    this.noRegistrasi = '-',
    this.noKk = '-',
    String? namaKepalaKeluarga,
    this.kepalaKeluarga,
    this.alamat,
    this.kampung,
    this.totalAnak = 0,
  }) : namaKepalaKeluarga = namaKepalaKeluarga ?? name;

  String get initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'WM';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['roles'];
    final rolesList = rawRoles is List
        ? rawRoles.map((e) => e.toString()).toList()
        : <String>[];

    final resolvedName =
        json['name']?.toString() ??
        json['nama_kepala_keluarga']?.toString() ??
        'Wali Murid';

    return UserModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse('${json['id'] ?? json['user_id'] ?? 0}') ?? 0,
      name: resolvedName,
      email: json['email']?.toString(),
      username: json['username']?.toString(),
      noHp: json['no_hp']?.toString(),
      role: json['role']?.toString() ?? 'wali-murid',
      roles: rolesList,
      photo: ApiClient.resolveImageUrl(
        json['photo']?.toString() ?? json['foto_url']?.toString(),
      ),
      tahunPelajaran:
          json['tahun_pelajaran']?.toString() ?? '1447/1448 H | 2026/2027 M',
      tahunPelajaranId: json['tahun_pelajaran_id'] is int
          ? json['tahun_pelajaran_id']
          : int.tryParse('${json['tahun_pelajaran_id'] ?? ''}'),
      isWaliMurid: json['is_wali_murid'] ?? true,
      waliMuridId: json['wali_murid_id'] is int
          ? json['wali_murid_id']
          : int.tryParse('${json['wali_murid_id'] ?? ''}'),
      noRegistrasi: json['no_registrasi']?.toString() ?? '-',
      noKk: json['no_kk']?.toString() ?? '-',
      namaKepalaKeluarga:
          json['nama_kepala_keluarga']?.toString() ?? resolvedName,
      kepalaKeluarga: json['kepala_keluarga']?.toString(),
      alamat: json['alamat']?.toString(),
      kampung: json['kampung']?.toString(),
      totalAnak: json['total_anak'] is int
          ? json['total_anak']
          : int.tryParse('${json['total_anak'] ?? 0}') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'username': username,
      'no_hp': noHp,
      'role': role,
      'roles': roles,
      'photo': photo,
      'tahun_pelajaran': tahunPelajaran,
      'tahun_pelajaran_id': tahunPelajaranId,
      'is_wali_murid': isWaliMurid,
      'wali_murid_id': waliMuridId,
      'no_registrasi': noRegistrasi,
      'no_kk': noKk,
      'nama_kepala_keluarga': namaKepalaKeluarga,
      'kepala_keluarga': kepalaKeluarga,
      'alamat': alamat,
      'kampung': kampung,
      'total_anak': totalAnak,
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? username,
    String? noHp,
    String? photo,
    bool setPhotoNull = false,
    String? alamat,
    String? kampung,
    int? totalAnak,
  }) {
    final String? nextPhoto = setPhotoNull ? null : (photo ?? this.photo);
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      username: username ?? this.username,
      noHp: noHp ?? this.noHp,
      role: role,
      roles: roles,
      photo: nextPhoto,
      tahunPelajaran: tahunPelajaran,
      tahunPelajaranId: tahunPelajaranId,
      isWaliMurid: isWaliMurid,
      waliMuridId: waliMuridId,
      noRegistrasi: noRegistrasi,
      noKk: noKk,
      namaKepalaKeluarga: name ?? namaKepalaKeluarga,
      kepalaKeluarga: kepalaKeluarga,
      alamat: alamat ?? this.alamat,
      kampung: kampung ?? this.kampung,
      totalAnak: totalAnak ?? this.totalAnak,
    );
  }
}
