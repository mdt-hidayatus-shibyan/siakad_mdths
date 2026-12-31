import 'package:flutter/material.dart';

class ChangelogEntry {
  final String title;
  final String description;

  const ChangelogEntry({required this.title, required this.description});
}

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

class AppVersionConfig {
  AppVersionConfig._();

  static const String appTitle = 'Koperasi - MDTHS';
  static const String appSubtitle = 'POS Kasir Koperasi MDT Hidayatus Shibyan';
  static const String version = '1.0.0';
  static const String buildNumber = '2026.12.31';
  static const String releaseDate = 'Desember 2026';
  static const String statusBadge = 'Versi Stabil';
  static const bool isLatest = true;

  static const String releaseSubtitle = 'Initial Release - Desember 2026';
  static const String releaseBadge = 'POS Kasir v1.0';

  static const List<ChangelogEntry> newFeatures = [
    ChangelogEntry(
      title: 'Kasir POS & Scan Barcode Code 128',
      description:
          'Transaksi cepat menggunakan kamera HP atau scanner barcode eksternal dengan dukungan produk ritel dan paket bundling kitab/seragam.',
    ),
    ChangelogEntry(
      title: 'Pembayaran Auto-Debet Tabungan Madrasah',
      description:
          'Terintegrasi langsung dengan rekening Tabungan Murid dan Ustadz untuk pembayaran tanpa uang tunai, plus Tunai, QRIS, Transfer, dan Hutang.',
    ),
    ChangelogEntry(
      title: 'Cetak Struk Thermal Bluetooth 58mm/80mm & PDF',
      description:
          'Mendukung pencetakan struk belanja langsung melalui printer thermal Bluetooth serta ekspor struk digital PDF.',
    ),
    ChangelogEntry(
      title: 'Inventaris, Mutasi Stok, Opname & Laporan Laba Rugi',
      description:
          'Kelola katalog produk, pantau stok menipis, catat restock/opname, kulakan supplier, pelunasan piutang, void transaksi, dan laporan omzet/HPP.',
    ),
  ];

  static const List<ChangelogEntry> improvements = [
    ChangelogEntry(
      title: 'Desain Material 3 Expressive Seragam',
      description:
          'Mengadopsi sistem desain, 10 preset warna, dan Super AMOLED Dark Mode yang identik dengan aplikasi Ustadz MDTHS.',
    ),
    ChangelogEntry(
      title: 'Keamanan Khusus Role Petugas Koperasi',
      description:
          'Autentikasi berbasis Laravel Sanctum dengan isolasi penuh untuk akun role petugas-koperasi.',
    ),
  ];

  static const String devName = 'Mikyal Adly Ghoffar Hasin';
  static const String devRole = 'Sekretaris & Pengembang Sistem Informasi';
  static const String devInstitution = 'MDT Hidayatus Shibyan';
  static const String devDescription =
      'Aplikasi Kasir POS Koperasi Madrasah yang dirancang untuk mempercepat layanan belanja kitab, seragam, dan perlengkapan murid secara transparan dan terintegrasi.';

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
      value: 'Laravel Sanctum (Role petugas-koperasi)',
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
    'Provider',
    'ESC/POS Thermal',
  ];

  static const String copyrightYear = '2026';
  static const String copyrightOwner = 'MDT Hidayatus Shibyan';
  static const String copyrightSubtitle =
      'All Rights Reserved • Koperasi POS MDTHS Mobile';
}
