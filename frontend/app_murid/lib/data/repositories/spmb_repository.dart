import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/spmb_model.dart';

class SpmbRepository {
  final Dio _dio = ApiClient().dio;

  String _extractError(DioException e, String fallback) {
    if (e.response?.data is Map) {
      final data = e.response!.data as Map;
      if (data['errors'] is Map && (data['errors'] as Map).isNotEmpty) {
        final first = (data['errors'] as Map).values.first;
        if (first is List && first.isNotEmpty) {
          return first.first.toString();
        }
      }
      if (data['message'] != null && data['message'].toString().isNotEmpty) {
        return data['message'].toString();
      }
    }
    return fallback;
  }

  Future<SpmbMetaModel> getMeta() async {
    try {
      final res = await _dio.get(ApiConstants.spmbMeta);
      if (res.statusCode == 200 && res.data['success'] == true) {
        return SpmbMetaModel.fromJson(
          Map<String, dynamic>.from(res.data['data'] ?? {}),
        );
      }
      throw Exception(res.data['message'] ?? 'Gagal memuat data SPMB.');
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Gagal terhubung ke server SPMB.'));
    }
  }

  Future<SpmbWaliSummary?> checkKk(String noKk) async {
    try {
      final res = await _dio.post(
        ApiConstants.spmbCheckKk,
        data: {'no_kk': noKk},
      );
      if (res.statusCode == 200 && res.data['success'] == true) {
        if (res.data['found'] == true && res.data['data'] is Map) {
          return SpmbWaliSummary.fromJson(
            Map<String, dynamic>.from(res.data['data']),
          );
        }
        return null;
      }
      throw Exception(res.data['message'] ?? 'Gagal memeriksa Nomor KK.');
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Gagal memeriksa Nomor KK.'));
    }
  }

  Future<SpmbWaliSummary> registerWali({
    required String noKk,
    required String kepalaKeluarga,
    required String namaKepalaKeluarga,
    required String noHp,
    required int kampungId,
    String? alamatDetail,
  }) async {
    try {
      final res = await _dio.post(
        ApiConstants.spmbRegisterWali,
        data: {
          'no_kk': noKk,
          'kepala_keluarga': kepalaKeluarga,
          'nama_kepala_keluarga': namaKepalaKeluarga,
          'no_hp': noHp,
          'kampung_id': kampungId,
          if (alamatDetail != null && alamatDetail.trim().isNotEmpty)
            'alamat_detail': alamatDetail.trim(),
        },
      );
      if ((res.statusCode == 200 || res.statusCode == 201) &&
          res.data['success'] == true) {
        return SpmbWaliSummary.fromJson(
          Map<String, dynamic>.from(res.data['data']),
        );
      }
      throw Exception(
        res.data['message'] ?? 'Gagal menyimpan data profil keluarga.',
      );
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Gagal menyimpan data keluarga.'));
    }
  }

  Future<PendaftaranSpmbModel> registerMurid({
    required int waliMuridId,
    int? tahunPelajaranId,
    required int levelId,
    required String namaLengkap,
    String? namaPanggilan,
    required String jenisKelamin,
    String? nik,
    String? nisn,
    String? tempatLahir,
    String? tanggalLahir,
    int? anakKe,
    required String hubKel,
    String? nikAyah,
    String? namaAyah,
    required String statusAyah,
    String? nikIbu,
    String? namaIbu,
    required String statusIbu,
    String? fotoPath,
  }) async {
    try {
      final Map<String, dynamic> fields = {
        'wali_murid_id': waliMuridId,
        if (tahunPelajaranId != null) 'tahun_pelajaran_id': tahunPelajaranId,
        'level_id': levelId,
        'nama_lengkap': namaLengkap,
        if (namaPanggilan != null && namaPanggilan.trim().isNotEmpty)
          'nama_panggilan': namaPanggilan.trim(),
        'jenis_kelamin': jenisKelamin,
        if (nik != null && nik.trim().isNotEmpty) 'nik': nik.trim(),
        if (nisn != null && nisn.trim().isNotEmpty) 'nisn': nisn.trim(),
        if (tempatLahir != null && tempatLahir.trim().isNotEmpty)
          'tempat_lahir': tempatLahir.trim(),
        if (tanggalLahir != null && tanggalLahir.trim().isNotEmpty)
          'tanggal_lahir': tanggalLahir.trim(),
        if (anakKe != null) 'anak_ke': anakKe,
        'hub_kel': hubKel,
        if (nikAyah != null && nikAyah.trim().isNotEmpty)
          'nik_ayah': nikAyah.trim(),
        if (namaAyah != null && namaAyah.trim().isNotEmpty)
          'nama_ayah': namaAyah.trim(),
        'status_ayah': statusAyah,
        if (nikIbu != null && nikIbu.trim().isNotEmpty)
          'nik_ibu': nikIbu.trim(),
        if (namaIbu != null && namaIbu.trim().isNotEmpty)
          'nama_ibu': namaIbu.trim(),
        'status_ibu': statusIbu,
      };

      dynamic payload = fields;
      Options? options;
      if (fotoPath != null && fotoPath.isNotEmpty) {
        fields['foto'] = await MultipartFile.fromFile(fotoPath);
        payload = FormData.fromMap(fields);
        options = Options(contentType: 'multipart/form-data');
      }

      final res = await _dio.post(
        ApiConstants.spmbRegisterMurid,
        data: payload,
        options: options,
      );

      if ((res.statusCode == 200 || res.statusCode == 201) &&
          res.data['success'] == true) {
        return PendaftaranSpmbModel.fromJson(
          Map<String, dynamic>.from(res.data['data']),
        );
      }
      throw Exception(
        res.data['message'] ?? 'Gagal mengirim formulir pendaftaran SPMB.',
      );
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Gagal mengirim pendaftaran SPMB.'));
    }
  }

  Future<List<PendaftaranSpmbModel>> checkStatus(String keyword) async {
    try {
      final res = await _dio.get(
        ApiConstants.spmbStatus,
        queryParameters: {'keyword': keyword},
      );
      if (res.statusCode == 200 && res.data['success'] == true) {
        final rawList = res.data['data'] as List<dynamic>? ?? [];
        return rawList
            .map((e) => PendaftaranSpmbModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      throw Exception(res.data['message'] ?? 'Gagal memeriksa status SPMB.');
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Gagal memeriksa status pendaftaran.'));
    }
  }

  Future<Map<String, dynamic>> getWaliSpmbList() async {
    try {
      final res = await _dio.get(ApiConstants.waliSpmb);
      if (res.statusCode == 200 && res.data['success'] == true) {
        final data = Map<String, dynamic>.from(res.data['data'] ?? {});
        final wali = data['wali'] is Map
            ? SpmbWaliSummary.fromJson(Map<String, dynamic>.from(data['wali']))
            : null;
        final rawList = data['pendaftaran'] as List<dynamic>? ?? [];
        final list = rawList
            .map((e) => PendaftaranSpmbModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        return {'wali': wali, 'pendaftaran': list};
      }
      throw Exception(res.data['message'] ?? 'Gagal memuat riwayat SPMB.');
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Gagal memuat riwayat SPMB keluarga.'));
    }
  }
}
