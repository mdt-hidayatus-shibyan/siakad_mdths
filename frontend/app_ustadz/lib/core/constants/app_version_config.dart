import 'package:flutter/material.dart';

/// Model item catatan rilis (changelog)
class ChangelogEntry {
  final String title;
  final String description;

  const ChangelogEntry({required this.title, required this.description});
}

/// Model item detail informasi pengembang
class DeveloperInfoEntry {
  final IconData icon;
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
  static const String version = '3.7.2';
  static const String buildNumber = '2026.12.25';
  static const String releaseDate = 'Desember 2026';
  static const String statusBadge = 'Versi Stabil';
  static const bool isLatest = true;

  // ---------------------------------------------------------------------------
  // 2. CATATAN RILIS (CHANGELOG)
  // ---------------------------------------------------------------------------
  static const String releaseSubtitle = 'Stable Release - Desember 2026';
  static const String releaseBadge = 'Stable Version';

  /// Ubah / tambahkan fitur baru di sini:
  static const List<ChangelogEntry> newFeatures = [
    ChangelogEntry(
      title: 'Progres Input Nilai Ujian IMNI',
      description:
          'Fitur ini memungkinkan guru untuk memantau progres input nilai ujian IMNI secara real-time, sehingga memudahkan pengawasan dan evaluasi hasil ujian.',
    ),
    ChangelogEntry(
      title: 'Catatan Khusus Ustadz',
      description:
          'Fitur ini memungkinkan ustadz untuk menambahkan catatan khusus terkait murid, yang dapat digunakan untuk evaluasi dan tindak lanjut pembelajaran.',
    ),
    ChangelogEntry(
      title: 'Catatan Wali Ruangan',
      description:
          'Fitur ini memungkinkan Wali Ruangan untuk menambahkan catatan khusus terkait murid, yang dapat digunakan untuk evaluasi dan tindak lanjut pembelajaran.',
    ),
    ChangelogEntry(
      title: 'Catatan Evaluasi Ikhtibar',
      description:
          'Fitur ini memungkinkan BPH dan Koordinator Divisi untuk menambahkan catatan evaluasi ikhtibar terkait jalannya Ikhtibar, yang dapat digunakan untuk evaluasi dan tindak lanjut kegiatan.',
    ),
  ];

  /// 🛠️ DAFTAR PERBAIKAN & PENINGKATAN SISTEM
  /// Ubah / tambahkan perbaikan bug atau peningkatan sistem di sini:
  static const List<ChangelogEntry> improvements = [
    ChangelogEntry(
      title: 'Mode Perbaikan Sistem',
      description:
          'Aplikasi terkunci sementara untuk perbaikan sistem, sehingga pengguna tidak dapat mengakses aplikasi selama proses pemeliharaan berlangsung.',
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
      icon: Icons.developer_mode_rounded,
      label: 'Framework & Bahasa',
      value: 'Flutter (Dart)',
    ),
    DeveloperInfoEntry(
      icon: Icons.dns_rounded,
      label: 'Backend & Server',
      value: 'Laravel REST API & MySQL',
    ),
    DeveloperInfoEntry(
      icon: Icons.security_rounded,
      label: 'Keamanan Autentikasi',
      value: 'Laravel Sanctum Token',
    ),
    DeveloperInfoEntry(
      icon: Icons.domain_rounded,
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
