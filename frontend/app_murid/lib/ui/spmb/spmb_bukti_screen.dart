import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/currency_helper.dart';
import '../../core/utils/haptic_helper.dart';
import '../../data/models/spmb_model.dart';
import '../widgets/app_avatar.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/glass_card.dart';

class SpmbBuktiScreen extends StatelessWidget {
  final PendaftaranSpmbModel pendaftaran;

  const SpmbBuktiScreen({super.key, required this.pendaftaran});

  Color _statusColor() {
    if (pendaftaran.isDiterima) return const Color(0xFF15803D);
    if (pendaftaran.isDitolak) return AppColors.roseDanger;
    return AppColors.amberAccent;
  }

  IconData _statusIcon() {
    if (pendaftaran.isDiterima) return Icons.verified_rounded;
    if (pendaftaran.isDitolak) return Icons.cancel_rounded;
    return Icons.hourglass_top_rounded;
  }

  Future<void> _openCetakBukti(BuildContext context) async {
    final targetUrl = pendaftaran.buktiCetakUrl ?? pendaftaran.buktiUrl;
    if (targetUrl == null || targetUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tautan cetak bukti belum tersedia.'),
          backgroundColor: AppColors.roseDanger,
        ),
      );
      return;
    }

    HapticHelper.medium();
    final uri = Uri.tryParse(targetUrl);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _copyNomor(BuildContext context) {
    HapticHelper.light();
    Clipboard.setData(ClipboardData(text: pendaftaran.nomorPendaftaran));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Nomor pendaftaran ${pendaftaran.nomorPendaftaran} disalin.',
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final statusColor = _statusColor();

    return Scaffold(
      appBar: CustomAppBar(
        titleText: 'Bukti Pendaftaran SPMB',
        subtitleText: pendaftaran.nomorPendaftaran,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            // 1. Hero Status & Nomor Pendaftaran
            M3StaggeredFadeSlide(
              index: 0,
              child: GlassCard(
                padding: const EdgeInsets.all(20),
                borderRadius: 24,
                enablePressAnimation: false,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_statusIcon(), size: 15, color: statusColor),
                          const SizedBox(width: 6),
                          Text(
                            pendaftaran.statusPendaftaran.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'NOMOR PENDAFTARAN',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            pendaftaran.nomorPendaftaran,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.4,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _copyNomor(context),
                          icon: Icon(
                            Icons.copy_rounded,
                            size: 18,
                            color: colorScheme.primary,
                          ),
                          tooltip: 'Salin Nomor Pendaftaran',
                        ),
                      ],
                    ),
                    Text(
                      'Didaftarkan: ${pendaftaran.tanggalDaftar}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (pendaftaran.nismDiberikan != null &&
                        pendaftaran.nismDiberikan!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF15803D).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'NISM Resmi Diberikan: ${pendaftaran.nismDiberikan}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF15803D),
                          ),
                        ),
                      ),
                    ],
                    if (pendaftaran.catatanAdmin != null &&
                        pendaftaran.catatanAdmin!.trim().isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: statusColor.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Text(
                          'Catatan Admin: ${pendaftaran.catatanAdmin}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // 2. Profil Calon Murid
            M3StaggeredFadeSlide(
              index: 1,
              child: GlassCard(
                padding: const EdgeInsets.all(18),
                borderRadius: 22,
                enablePressAnimation: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AppAvatar(
                          imageUrl: pendaftaran.fotoUrl,
                          name: pendaftaran.namaLengkap,
                          radius: 26,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pendaftaran.namaLengkap,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${pendaftaran.namaLevel} • ${pendaftaran.namaTingkat}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1),
                    const SizedBox(height: 10),
                    _infoRow(
                      context,
                      'Tahun Pelajaran',
                      pendaftaran.tahunPelajaran,
                    ),
                    _infoRow(
                      context,
                      'Jenis Kelamin',
                      pendaftaran.jenisKelamin == 'L'
                          ? 'Laki-laki'
                          : 'Perempuan',
                    ),
                    if (pendaftaran.tempatLahir != null ||
                        pendaftaran.tanggalLahir != null)
                      _infoRow(
                        context,
                        'Tempat, Tgl Lahir',
                        '${pendaftaran.tempatLahir ?? '-'}, ${pendaftaran.tanggalLahir ?? '-'}',
                      ),
                    _infoRow(context, 'Hubungan Keluarga', pendaftaran.hubKel),
                    _infoRow(
                      context,
                      'Nama Ayah',
                      '${pendaftaran.namaAyah ?? '-'} (${pendaftaran.statusAyah})',
                    ),
                    _infoRow(
                      context,
                      'Nama Ibu',
                      '${pendaftaran.namaIbu ?? '-'} (${pendaftaran.statusIbu})',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // 3. Info Wali & Biaya Pendaftaran
            M3StaggeredFadeSlide(
              index: 2,
              child: GlassCard(
                padding: const EdgeInsets.all(18),
                borderRadius: 22,
                enablePressAnimation: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Informasi Wali & Administrasi',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _infoRow(context, 'Kepala Keluarga', pendaftaran.waliNama),
                    _infoRow(
                      context,
                      'No. Registrasi Wali',
                      '#${pendaftaran.waliNoRegistrasi}',
                    ),
                    _infoRow(
                      context,
                      'Zonasi Kampung',
                      pendaftaran.waliKampung,
                    ),
                    const Divider(height: 20),
                    if (pendaftaran.rincianBiaya.isNotEmpty) ...[
                      ...pendaftaran.rincianBiaya.map(
                        (b) => _infoRow(
                          context,
                          '[${b.kodeTagihan}] ${b.namaTagihan}',
                          CurrencyHelper.format(b.nominal),
                        ),
                      ),
                      const Divider(height: 16),
                    ],
                    _infoRow(
                      context,
                      'Total Biaya SPMB',
                      pendaftaran.nominalBiaya > 0
                          ? CurrencyHelper.format(pendaftaran.nominalBiaya)
                          : 'Belum Diatur / Gratis',
                    ),
                    _infoRow(
                      context,
                      'Status Pembayaran',
                      pendaftaran.statusPembayaran,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // 4. Tombol Cetak / Simpan Bukti
            SizedBox(
              height: 52,
              child: M3ScaleOnPress(
                onTap: () => _openCetakBukti(context),
                pressedScale: 0.96,
                borderRadius: BorderRadius.circular(14),
                child: FilledButton.icon(
                  onPressed: () => _openCetakBukti(context),
                  icon: const Icon(Icons.print_rounded, size: 19),
                  label: const Text(
                    'Cetak / Unduh Kartu Bukti Pendaftaran',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Simpan nomor pendaftaran atau cetak kartu bukti ini untuk verifikasi berkas di kantor MDT Hidayatus Shibyan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.4,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
