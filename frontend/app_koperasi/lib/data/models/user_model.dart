import '../../core/network/api_client.dart';

class UserModel {
  final int id;
  final String name;
  final String? email;
  final String? username;
  final String role;
  final List<String> roles;
  final List<String> permissions;
  final bool isPetugasKoperasi;
  final String? photo;
  final String? noHp;
  final int? tahunPelajaranId;
  final String tahunPelajaran;

  UserModel({
    required this.id,
    required this.name,
    this.email,
    this.username,
    required this.role,
    this.roles = const [],
    this.permissions = const [],
    this.isPetugasKoperasi = true,
    this.photo,
    this.noHp,
    this.tahunPelajaranId,
    required this.tahunPelajaran,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'PK';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawRoles = (json['roles'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];
    final rawPerms = (json['permissions'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? 'Petugas Koperasi',
      email: json['email']?.toString(),
      username: json['username']?.toString(),
      role: json['role']?.toString() ?? 'petugas-koperasi',
      roles: rawRoles,
      permissions: rawPerms,
      isPetugasKoperasi: json['is_petugas_koperasi'] == true ||
          rawRoles.contains('petugas-koperasi') ||
          rawRoles.contains('administrator') ||
          json['role'] == 'petugas-koperasi' ||
          json['role'] == 'administrator',
      photo: ApiClient.resolveImageUrl(
        json['foto_url']?.toString() ?? json['photo']?.toString(),
      ),
      noHp: json['no_hp']?.toString(),
      tahunPelajaranId: (json['tahun_pelajaran_id'] as num?)?.toInt(),
      tahunPelajaran:
          json['tahun_pelajaran']?.toString() ?? '1447-1448 H | 2026-2027 M',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'username': username,
      'role': role,
      'roles': roles,
      'permissions': permissions,
      'is_petugas_koperasi': isPetugasKoperasi,
      'photo': photo,
      'foto_url': photo,
      'no_hp': noHp,
      'tahun_pelajaran_id': tahunPelajaranId,
      'tahun_pelajaran': tahunPelajaran,
    };
  }
}
