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
class AppVersionConfig {
  AppVersionConfig._();

  // ---------------------------------------------------------------------------
  // 1. INFORMASI & NOMOR VERSI APLIKASI
  // ---------------------------------------------------------------------------
  static const String appTitle = 'Wali Murid - MDTHS';
  static const String appSubtitle = 'MDT Hidayatus Shibyan';
  static const String version = '2.0.5';
  static const String buildNumber = '2026.12.25';
  static const String releaseDate = 'Desember 2026';
  static const String statusBadge = 'Versi Stabil';
  static const bool isLatest = true;

  // ---------------------------------------------------------------------------
  // 2. CATATAN RILIS (CHANGELOG)
  // ---------------------------------------------------------------------------
  static const String releaseSubtitle = 'Stable Release - Desember 2026';
  static const String releaseBadge = 'Stable Version';

  static const List<ChangelogEntry> newFeatures = [
    ChangelogEntry(
      title: 'Login Standar & Aktivasi Akun Mandiri',
      description:
          'Masuk lebih aman menggunakan Username atau Email beserta Kata Sandi, dilengkapi fitur aktivasi akun mandiri dan pemulihan Lupa Kata Sandi via OTP Email.',
    ),
    ChangelogEntry(
      title: 'Tampilan Material 3 Expressive Seragam',
      description:
          'Desain modern selaras dengan aplikasi Ustadz & Sekretaris, termasuk 11 pilihan warna aksen, Mode Gelap AMOLED, dan indikator sinyal real-time.',
    ),
    ChangelogEntry(
      title: 'Monitoring Multi-Anak Terpadu',
      description:
          'Pantau SPP 11 Bulan Hijriyah, Tagihan Non-SPP & KK, Kas Ruangan, Tabungan, Koperasi, Presensi, Jadwal, Rapor, dan Kenaikan Kelas dalam satu akun keluarga.',
    ),
  ];

  static const List<ChangelogEntry> improvements = [
    ChangelogEntry(
      title: 'Arsitektur Modular & Keamanan Sesi',
      description:
          'Penanganan sesi berakhir otomatis (401), layar pemeliharaan sistem (503), serta pengelolaan akun login mandiri di menu Akun.',
    ),
  ];

  // ---------------------------------------------------------------------------
  // 3. INFORMASI PENGEMBANG (DEVELOPER)
  // ---------------------------------------------------------------------------
  static const String devName = 'Mikyal Adly Ghoffar Hasin';
  static const String devRole = 'Sekretaris & Pengembang Sistem Informasi';
  static const String devInstitution = 'MDT Hidayatus Shibyan';
  static const String devDescription =
      'Aplikasi ini dirancang untuk memudahkan orang tua dan wali murid dalam memantau perkembangan akademik, kehadiran, keuangan, serta pengumuman resmi MDT Hidayatus Shibyan secara transparan.';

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
