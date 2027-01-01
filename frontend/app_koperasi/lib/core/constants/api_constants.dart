class ApiConstants {
  ApiConstants._();

  // WAJIB tetap 'app_koperasi' (identifier API backend), JANGAN ubah ke nama tampilan aplikasi
  static const String appSource = 'app_koperasi';

  // Backend API URL
  // static const String defaultBaseUrl = 'http://127.0.0.1:8000/api';
  static const String defaultBaseUrl =
      'https://mdt-hidayatus-shibyan.sch.id/api';

  // Auth & Akun
  static const String login = '/login';
  static const String logout = '/logout';
  static const String profile = '/profile';
  static const String updatePassword = '/profile/update-password';
  static const String updateAccount = '/profile/update-account';
  static const String forgotPassword = '/forgot-password';
  static const String verifyOtp = '/verify-otp';
  static const String resetPassword = '/reset-password';

  // Bantuan & Sistem
  static const String bantuanKontak = '/bantuan/kontak';
  static const String bantuanLaporan = '/bantuan/laporan';
  static const String bantuanRiwayat = '/bantuan/riwayat';
  static const String appVersion = '/app-version';
  static const String appStatus = '/app-status';

  // Koperasi — Dashboard
  static const String koperasiDashboard = '/koperasi/dashboard';

  // Koperasi — Kasir POS
  static const String posKatalog = '/koperasi/pos/katalog';
  static const String posCariBarcode = '/koperasi/pos/cari-barcode';
  static const String posCariPelanggan = '/koperasi/pos/cari-pelanggan';
  static const String posPaketRekomendasi = '/koperasi/pos/paket-rekomendasi';
  static const String posCheckout = '/koperasi/pos/checkout';
  static const String posStruk = '/koperasi/pos/struk';

  // Koperasi — Riwayat Transaksi, Piutang & Void
  static const String transaksiList = '/koperasi/transaksi';
  static String transaksiDetail(int id) => '/koperasi/transaksi/$id';
  static String transaksiLunasi(int id) => '/koperasi/transaksi/$id/lunasi';
  static String transaksiBatal(int id) => '/koperasi/transaksi/$id/batal';

  // Koperasi — Inventaris (Kategori, Produk, Paket)
  static const String kategoriList = '/koperasi/kategori';
  static String kategoriUpdate(int id) => '/koperasi/kategori/$id';
  static String kategoriDelete(int id) => '/koperasi/kategori/$id';
  static String kategoriToggle(int id) =>
      '/koperasi/kategori/$id/toggle-status';
  static const String produkList = '/koperasi/produk';
  static String produkUpdate(int id) => '/koperasi/produk/$id';
  static String produkToggle(int id) => '/koperasi/produk/$id/toggle-status';
  static const String paketList = '/koperasi/paket';

  // Koperasi — Stok & Kartu Mutasi
  static const String stokMutasi = '/koperasi/stok/mutasi';
  static const String stokRestock = '/koperasi/stok/restock';
  static const String stokOpname = '/koperasi/stok/opname';

  // Koperasi — Pembelian / Kulakan Supplier (Full CRUD)
  static const String pembelianList = '/koperasi/pembelian';
  static String pembelianDetail(int id) => '/koperasi/pembelian/$id';
  static String pembelianUpdate(int id) => '/koperasi/pembelian/$id';
  static String pembelianDelete(int id) => '/koperasi/pembelian/$id';
  static String pembelianLunasi(int id) => '/koperasi/pembelian/$id/lunasi';
  static String pembelianBatal(int id) => '/koperasi/pembelian/$id/batal';

  // Koperasi — Laporan Omzet, HPP & Laba Kotor
  static const String laporanKoperasi = '/koperasi/laporan';

  /// Format URL foto/gambar dari backend agar cocok dengan host yang aktif.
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

  /// Format URL web / struk agar mengarah ke host backend yang aktif.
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
