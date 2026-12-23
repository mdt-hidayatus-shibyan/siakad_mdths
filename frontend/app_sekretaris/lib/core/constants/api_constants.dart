class ApiConstants {
  ApiConstants._();

  // Backend API URL
  // static const String defaultBaseUrl = 'http://127.0.0.1:8000/api';
  static const String defaultBaseUrl =
      'https://mdt-hidayatus-shibyan.sch.id/api';

  // Autentikasi & Profil
  static const String login = '/login';
  static const String logout = '/logout';
  static const String profile = '/profile';
  static const String updatePassword = '/profile/update-password';
  static const String updateAccount = '/profile/update-account';
  static const String forgotPassword = '/forgot-password';
  static const String verifyOtp = '/verify-otp';
  static const String resetPassword = '/reset-password';

  // Beranda, Kalender & Anggota Ruangan
  static const String dashboard = '/dashboard';
  static const String pengumuman = '/pengumuman';
  static const String kalender = '/kalendar-pendidikan';
  static const String muridRuangan = '/murid/ruangan';

  // 1. Presensi Murid & 2. Presensi Ustadz
  static const String presensiSesi = '/presensi-murid/sesi';
  static const String presensiMurid = '/presensi-murid/murid';
  static const String presensiSimpan = '/presensi-murid/simpan';
  static const String presensiKegiatanMurid = '/presensi-kegiatan/murid';
  static const String presensiKegiatanSimpanMurid =
      '/presensi-kegiatan/simpan-murid';
  static const String presensiUstadzSesi = '/presensi-ustadz/sesi';
  static const String presensiUstadzCheckin = '/presensi-ustadz/checkin';
  static const String presensiKegiatanCheckinUstadz =
      '/presensi-kegiatan/checkin-ustadz';
  static const String presensiUstadzDaftar = '/presensi-ustadz/daftar-ustadz';
  static const String presensiUstadzRiwayat = '/presensi-ustadz/riwayat';

  // 3. Kas Ruangan
  static const String kasRingkasan = '/kas-ruangan/ringkasan';
  static const String kasMuridList = '/kas-ruangan/murid-list';
  static const String kasSimpanBayar = '/kas-ruangan/simpan-bayar';
  static const String kasUpdateBayar = '/kas-ruangan/update-bayar';
  static const String kasHapusBayar = '/kas-ruangan/hapus-bayar';
  static const String kasRiwayatMurid = '/kas-ruangan/riwayat-murid';
  static const String kasPengaturan = '/kas-ruangan/pengaturan';
  static const String kasSetoranRiwayat = '/kas-ruangan/setoran/riwayat';
  static const String kasSetoranPenerima = '/kas-ruangan/setoran/penerima-list';
  static const String kasSetoranSimpan = '/kas-ruangan/setoran/simpan';
  static const String kasSetoranUpdate = '/kas-ruangan/setoran/update';
  static const String kasSetoranHapus = '/kas-ruangan/setoran/hapus';
  static const String kasPengeluaranRiwayat =
      '/kas-ruangan/pengeluaran/riwayat';
  static const String kasPengeluaranSimpan = '/kas-ruangan/pengeluaran/simpan';
  static const String kasPengeluaranUpdate = '/kas-ruangan/pengeluaran/update';
  static const String kasPengeluaranHapus = '/kas-ruangan/pengeluaran/hapus';

  // 4. Pembayaran Tagihan Non-SPP & 5. Lihat Tagihan SPP (Read-Only)
  static const String tagihanSppRingkasan = '/tagihan/spp/ringkasan';
  static const String tagihanSppMuridList = '/tagihan/spp/murid-list';
  static const String tagihanSppKartu = '/tagihan/spp/kartu';

  static const String tagihanNonSppMasterList = '/tagihan/non-spp/master-list';
  static const String tagihanNonSppRingkasan = '/tagihan/non-spp/ringkasan';
  static const String tagihanNonSppMuridList = '/tagihan/non-spp/murid-list';
  static const String tagihanNonSppBayar = '/tagihan/non-spp/bayar';
  static const String tagihanNonSppBatalBayar = '/tagihan/non-spp/batal-bayar';

  // 6. Lihat Jadwal Pelajaran & 7. Lihat Jadwal Ujian
  static const String jadwalPelajaran = '/jadwal-pelajaran';
  static const String jadwalUjian = '/jadwal-ujian';

  // 8. Laporan Pelanggaran & Perolehan Poin (Read-Only)
  static const String laporanPelanggaranMurid = '/laporan/pelanggaran-murid';

  // Bantuan & Versi Aplikasi
  static const String bantuanKontak = '/bantuan/kontak';
  static const String bantuanLaporan = '/bantuan/laporan';
  static const String bantuanRiwayat = '/bantuan/riwayat';
  static const String appVersion = '/app-version';
  static const String appStatus = '/app-status';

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
