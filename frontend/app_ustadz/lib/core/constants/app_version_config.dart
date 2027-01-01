import 'package:hugeicons/hugeicons.dart';

/// Model item catatan rilis (changelog)
class ChangelogEntry {
  final String title;
  final String description;

  const ChangelogEntry({required this.title, required this.description});
}

/// Model item detail informasi pengembang
class DeveloperInfoEntry {
  final List<List<dynamic>> icon;
  final String label;
  final String value;

  const DeveloperInfoEntry({
    required this.icon,
    required this.label,
    required this.value,
  });
}

/// ============================================================================
/// KONFIGURASI VERSI, CHANGELOG & PENGEMBANG (MANUAL & MANDIRI)
/// ============================================================================
/// File ini adalah Single Source of Truth untuk informasi versi aplikasi.
/// Tidak terhubung ke server API agar data yang tampil di aplikasi pengguna
/// selalu akurat 100% sesuai dengan versi aplikasi yang sedang terpasang di HP.
///
/// 📝 PETUNJUK PENGUBAHAN:
/// 1. Untuk mengubah versi: ganti nilai [version], [buildNumber], & [releaseDate].
/// 2. Untuk menambah fitur baru: tambahkan entri [ChangelogEntry] pada [newFeatures].
/// 3. Untuk menambah perbaikan: tambahkan entri [ChangelogEntry] pada [improvements].
/// ============================================================================
class AppVersionConfig {
  AppVersionConfig._();

  // ---------------------------------------------------------------------------
  // 1. INFORMASI & NOMOR VERSI APLIKASI
  // ---------------------------------------------------------------------------
  static const String appTitle = 'Ustadz - MDTHS';
  static const String appSubtitle = 'MDT Hidayatus Shibyan';
  static const String version = '3.8.3';
  static const String buildNumber = '2027.01.02';
  static const String releaseDate = 'Januari 2027';
  static const String statusBadge = 'Versi Stabil';
  static const bool isLatest = true;

  // ---------------------------------------------------------------------------
  // 2. CATATAN RILIS (CHANGELOG)
  // ---------------------------------------------------------------------------
  static const String releaseSubtitle = 'Stable Release - Januari 2027';
  static const String releaseBadge = 'Stable Version';

  /// Ubah / tambahkan fitur baru di sini:
  static const List<ChangelogEntry> newFeatures = [
    ChangelogEntry(
      title: 'Notifikasi Evaluasi Panitia Ikhtibar',
      description:
          'Pemberitahuan otomatis untuk Panitia Ikhtibar ketika ada evaluasi baru yang perlu diperiksa, sehingga memudahkan pengelolaan dan respons terhadap evaluasi.',
    ),
    ChangelogEntry(
      title: 'Mode Tablet',
      description:
          'Tampilan aplikasi kini mendukung mode tablet dengan tata letak yang lebih luas dan responsif, memberikan pengalaman pengguna yang lebih baik pada perangkat layar besar.',
    ),
    ChangelogEntry(
      title: 'HugeIcons v4.5.0',
      description:
          'Tampilan ikon diperbarui ke versi 4.5.0 dari HugeIcons, memberikan ikon-ikon baru yang lebih modern dan menarik untuk digunakan dalam aplikasi.',
    ),
  ];

  /// 🛠️ DAFTAR PERBAIKAN & PENINGKATAN SISTEM
  /// Ubah / tambahkan perbaikan bug atau peningkatan sistem di sini:
  static const List<ChangelogEntry> improvements = [
    ChangelogEntry(
      title: 'Perbaikan Tampilan Presensi di Home Page',
      description:
          'Perbaikan tampilan informasi presensi hari efektif atau kegiatan non KBM',
    ),
    ChangelogEntry(
      title: 'Perbaikan Presensi di hari Jumat Kegiatan Ikhtibar',
      description:
          'Presensi Kegiatan Ikhtibar pada hari Jumat kini dapat dilakukan dengan lancar tanpa kendala, memastikan keakuratan data presensi.',
    ),
    ChangelogEntry(
      title: 'Perbaikan Sistem',
      description:
          'Pemberitahuan untuk Sesi Login yang telah berakhir agar pengguna dapat masuk kembali dengan lancar.',
    ),
  ];

  // ---------------------------------------------------------------------------
  // 3. INFORMASI PENGEMBANG (DEVELOPER)
  // ---------------------------------------------------------------------------
  static const String devName = 'Mikyal Adly Ghoffar Hasin';
  static const String devRole = 'Sekretaris & Pengembang Sistem Informasi';
  static const String devInstitution = 'MDT Hidayatus Shibyan';
  static const String devDescription =
      'Aplikasi ini dirancang dan dikembangkan untuk mendukung digitalisasi tata kelola madrasah, presensi KBM, evaluasi catatan murid, serta transparansi pelaporan terpadu.';

  static const List<DeveloperInfoEntry> devDetails = [
    DeveloperInfoEntry(
      icon: HugeIcons.strokeRoundedSourceCode,
      label: 'Framework & Bahasa',
      value: 'Flutter (Dart)',
    ),
    DeveloperInfoEntry(
      icon: HugeIcons.strokeRoundedServerStack01,
      label: 'Backend & Server',
      value: 'Laravel REST API & MySQL',
    ),
    DeveloperInfoEntry(
      icon: HugeIcons.strokeRoundedSecurityCheck,
      label: 'Keamanan Autentikasi',
      value: 'Laravel Sanctum Token',
    ),
    DeveloperInfoEntry(
      icon: HugeIcons.strokeRoundedBuilding01,
      label: 'Lembaga',
      value: 'MDT Hidayatus Shibyan',
    ),
  ];

  static const List<String> techStacks = [
    'Flutter',
    'Dart',
    'Laravel',
    'REST API',
    'MySQL',
    'Provider',
  ];

  // ---------------------------------------------------------------------------
  // 4. FOOTER & HAK CIPTA
  // ---------------------------------------------------------------------------
  static const String copyrightYear = '2026';
  static const String copyrightOwner = 'MDT Hidayatus Shibyan';
  static const String copyrightSubtitle =
      'All Rights Reserved • SIAKAD MDTHS Mobile';
}
