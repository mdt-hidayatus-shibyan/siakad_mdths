class ApiConstants {
  ApiConstants._();

  // Backend API URL
  // static const String defaultBaseUrl = 'http://127.0.0.1:8000/api';
  static const String defaultBaseUrl =
      'https://mdt-hidayatus-shibyan.sch.id/api';

  // Identitas Sumber Aplikasi
  static const String appSource = 'app_murid';

  // Autentikasi, Aktivasi Mandiri & Profil
  static const String login = '/login';
  static const String logout = '/logout';
  static const String profile = '/profile';
  static const String updatePassword = '/profile/update-password';
  static const String updateAccount = '/profile/update-account';
  static const String forgotPassword = '/forgot-password';
  static const String verifyOtp = '/verify-otp';
  static const String resetPassword = '/reset-password';
  static const String waliRegisterVerify = '/wali/register/verify';
  static const String waliRegisterSendOtp = '/wali/register/send-otp';
  static const String waliRegisterComplete = '/wali/register/complete';

  // Monitoring Wali & Murid (/wali/*)
  static const String dashboard = '/wali/dashboard';
  static const String detailAnak = '/wali/anak'; // + /{id}
  static const String tagihanAnak = '/wali/tagihan'; // + /{id}
  static const String tagihanWali = '/wali/tagihan-wali';
  static const String presensiAnak = '/wali/presensi'; // + /{id}
  static const String pelanggaranAnak = '/wali/pelanggaran'; // + /{id}
  static const String nilaiAnak = '/wali/nilai'; // + /{id}
  static const String jadwalAnak = '/wali/jadwal'; // + /{id}
  static const String kenaikanAnak = '/wali/kenaikan'; // + /{id}
  static const String dokumenAnak = '/wali/dokumen'; // + /{id}
  static const String pengumuman = '/wali/pengumuman';
  static const String tabunganAnak = '/wali/tabungan'; // + /{id}
  static const String tabunganKomplain = '/wali/tabungan/komplain';
  static const String koperasiAnak = '/wali/koperasi'; // + /{id}
  static const String kasRuanganAnak = '/wali/kas-ruangan'; // + /{id}
  static const String waliSpmb = '/wali/spmb';

  // SPMB Online (Publik & Terautentikasi)
  static const String spmbMeta = '/spmb/meta';
  static const String spmbCheckKk = '/spmb/check-kk';
  static const String spmbRegisterWali = '/spmb/register-wali';
  static const String spmbRegisterMurid = '/spmb/register-murid';
  static const String spmbStatus = '/spmb/status';

  // Kalender, Bantuan, & Status Sistem
  static const String kalender = '/kalendar-pendidikan';
  static const String bantuanKontak = '/bantuan/kontak';
  static const String bantuanLaporan = '/bantuan/laporan';
  static const String bantuanRiwayat = '/bantuan/riwayat';
  static const String appVersion = '/app-version';
  static const String appStatus = '/app-status';

  /// Format URL foto/gambar dari backend agar cocok dengan host aktif.
  static String? formatImageUrl(String? rawUrl, [String? customBaseUrl]) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return null;

    final trimmed = rawUrl.trim();
    final activeBase = (customBaseUrl != null && customBaseUrl.isNotEmpty)
        ? customBaseUrl
        : defaultBaseUrl;
    final baseUri = Uri.tryParse(activeBase);
    if (baseUri == null || !baseUri.hasScheme || !baseUri.hasAuthority) {
      return trimmed;
    }

    final targetHostAuthority = '${baseUri.scheme}://${baseUri.authority}';
    final rawUri = Uri.tryParse(trimmed);
    if (rawUri != null && rawUri.hasScheme && rawUri.hasAuthority) {
      if (rawUri.host == 'localhost' ||
          rawUri.host == '127.0.0.1' ||
          rawUri.host != baseUri.host) {
        final pathAndQuery =
            '${rawUri.path}${rawUri.hasQuery ? '?${rawUri.query}' : ''}';
        return '$targetHostAuthority$pathAndQuery';
      }
      return trimmed;
    }

    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      final cleanPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
      if (!cleanPath.startsWith('/storage/')) {
        return '$targetHostAuthority/storage$cleanPath';
      }
      return '$targetHostAuthority$cleanPath';
    }

    return trimmed;
  }

  /// Format URL dokumen/PDF/kwitansi agar mengarah ke host backend aktif.
  static String? formatWebUrl(String? rawUrl, [String? customBaseUrl]) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return null;

    final trimmed = rawUrl.trim();
    final activeBase = (customBaseUrl != null && customBaseUrl.isNotEmpty)
        ? customBaseUrl
        : defaultBaseUrl;
    final baseUri = Uri.tryParse(activeBase);
    if (baseUri == null || !baseUri.hasScheme || !baseUri.hasAuthority) {
      return trimmed;
    }

    final targetHostAuthority = '${baseUri.scheme}://${baseUri.authority}';
    final rawUri = Uri.tryParse(trimmed);
    if (rawUri != null && rawUri.hasScheme && rawUri.hasAuthority) {
      if (rawUri.host == 'localhost' ||
          rawUri.host == '127.0.0.1' ||
          rawUri.host != baseUri.host) {
        final pathAndQuery =
            '${rawUri.path}${rawUri.hasQuery ? '?${rawUri.query}' : ''}';
        return '$targetHostAuthority$pathAndQuery';
      }
      return trimmed;
    }

    final cleanPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$targetHostAuthority$cleanPath';
  }
}
