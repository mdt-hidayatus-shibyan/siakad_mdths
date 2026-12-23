import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../data/models/anak_model.dart';
import '../../../providers/dashboard_provider.dart';
import '../../../providers/murid_provider.dart';
import '../../widgets/child_switcher_bar.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/glass_card.dart';

class BiodataAnakScreen extends StatefulWidget {
  final AnakModel? anak;

  const BiodataAnakScreen({super.key, this.anak});

  @override
  State<BiodataAnakScreen> createState() => _BiodataAnakScreenState();
}

class _BiodataAnakScreenState extends State<BiodataAnakScreen> {
  int? _lastRequestedId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureDetailLoaded();
    });
  }

  void _ensureDetailLoaded({bool force = false}) {
    if (!mounted) return;
    final dashboard = context.read<DashboardProvider>();
    final activeAnak = dashboard.selectedAnak ?? widget.anak;
    if (activeAnak == null) return;

    if (force || _lastRequestedId != activeAnak.id) {
      _lastRequestedId = activeAnak.id;
      context.read<MuridProvider>().fetchDetailAnak(
        activeAnak.id,
        force: force,
      );
    }
  }

  String _formatTtl(AnakModel data) {
    final tempat = data.tempatLahir?.trim();
    final tgl = data.tanggalLahir?.trim();
    final hasTempat = tempat != null && tempat.isNotEmpty && tempat != '-';
    final hasTgl = tgl != null && tgl.isNotEmpty && tgl != '-';
    if (hasTempat && hasTgl) return '$tempat, $tgl';
    if (hasTempat) return tempat;
    if (hasTgl) return tgl;
    return '-';
  }

  String _formatOrangTua(String? nama, String? status) {
    final cleanNama = nama?.trim();
    if (cleanNama == null || cleanNama.isEmpty) return '-';
    final cleanStatus = status?.trim();
    if (cleanStatus != null &&
        cleanStatus.isNotEmpty &&
        cleanStatus.toLowerCase() != 'hidup') {
      return '$cleanNama ($cleanStatus)';
    }
    return cleanNama;
  }

  String _formatAnakKe(AnakModel data) {
    final ke = data.anakKe;
    final hub = data.hubKel?.trim();
    if (ke != null && hub != null && hub.isNotEmpty) {
      return 'Anak ke-$ke ($hub)';
    }
    if (ke != null) return 'Anak ke-$ke';
    if (hub != null && hub.isNotEmpty) return hub;
    return '-';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dashboard = context.watch<DashboardProvider>();
    final muridProvider = context.watch<MuridProvider>();
    final selectedAnak = dashboard.selectedAnak ?? widget.anak;

    if (selectedAnak != null && _lastRequestedId != selectedAnak.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _ensureDetailLoaded();
      });
    }

    final detailAnak = selectedAnak != null
        ? (muridProvider.getDetailFor(selectedAnak.id) ?? selectedAnak)
        : null;
    final isLoading =
        muridProvider.isLoadingDetail &&
        selectedAnak != null &&
        muridProvider.getDetailFor(selectedAnak.id) == null;

    return Scaffold(
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      appBar: const CustomAppBar(
        titleText: 'Biodata Murid',
        subtitleText: 'Identitas & Informasi Lengkap',
      ),
      body: detailAnak == null
          ? const EmptyStateView(
              icon: Icons.badge_outlined,
              title: 'Data Murid Belum Tersedia',
              description:
                  'Silakan buka Beranda terlebih dahulu untuk memuat daftar murid.',
            )
          : RefreshIndicator(
              onRefresh: () async {
                HapticHelper.light();
                _ensureDetailLoaded(force: true);
              },
              color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                children: [
                  if (dashboard.anakList.isNotEmpty) ...[
                    const ChildSwitcherBar(margin: EdgeInsets.zero),
                    const SizedBox(height: 12),
                  ],
                  if (isLoading)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          minHeight: 3,
                          color: isDark
                              ? AppColors.primaryDark
                              : AppColors.primaryLight,
                        ),
                      ),
                    ),
                  _buildProfileHeader(detailAnak, isDark),
                  const SizedBox(height: 16),
                  _buildIdentitasCard(detailAnak, isDark),
                  const SizedBox(height: 16),
                  _buildOrangTuaDomisiliCard(detailAnak, isDark),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileHeader(AnakModel anak, bool isDark) {
    final fotoUrl = ApiClient.resolveImageUrl(anak.foto);

    return GlassCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 24,
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark
                  ? AppColors.primaryDark.withValues(alpha: 0.2)
                  : AppColors.primaryLight.withValues(alpha: 0.1),
              border: Border.all(
                color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
                width: 2.5,
              ),
              image: fotoUrl != null
                  ? DecorationImage(
                      image: NetworkImage(fotoUrl),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: fotoUrl == null
                ? Center(
                    child: Text(
                      anak.namaLengkap.isNotEmpty
                          ? anak.namaLengkap.substring(0, 1).toUpperCase()
                          : 'M',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: isDark
                            ? AppColors.primaryDark
                            : AppColors.primaryLight,
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            anak.namaLengkap,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'NISM: ${anak.nism} • Ruangan: ${anak.ruangan ?? "-"}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
            ),
          ),
          if (anak.status != null && anak.status!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color:
                    (isDark ? AppColors.primaryDark : AppColors.primaryLight)
                        .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Status: ${anak.status}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.primaryDark
                      : AppColors.primaryLight,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIdentitasCard(AnakModel anak, bool isDark) {
    final genderText = anak.jenisKelamin == 'L'
        ? 'Laki-laki'
        : (anak.jenisKelamin == 'P' ? 'Perempuan' : '-');

    return GlassCard(
      padding: const EdgeInsets.all(18),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'INFORMASI IDENTITAS MURID',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
              color: isDark ? Colors.white60 : Colors.black54,
            ),
          ),
          const SizedBox(height: 14),
          _buildDataRow('Nama Lengkap', anak.namaLengkap, isDark),
          _buildDataRow('Nama Panggilan', anak.namaPanggilan ?? '-', isDark),
          _buildDataRow('NISM', anak.nism, isDark),
          _buildDataRow('NISN', anak.nisn ?? '-', isDark),
          _buildDataRow('NIK', anak.nik ?? '-', isDark),
          _buildDataRow('Jenis Kelamin', genderText, isDark),
          _buildDataRow('Tempat / Tgl Lahir', _formatTtl(anak), isDark),
          _buildDataRow('Urutan / Hub. Kel', _formatAnakKe(anak), isDark),
          if (anak.tahunMasuk != null)
            _buildDataRow('Tahun Masuk', anak.tahunMasuk!, isDark),
          if (anak.levelMasuk != null)
            _buildDataRow('Jenjang Masuk', anak.levelMasuk!, isDark),
        ],
      ),
    );
  }

  Widget _buildOrangTuaDomisiliCard(AnakModel anak, bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'INFORMASI ORANG TUA & DOMISILI',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
              color: isDark ? Colors.white60 : Colors.black54,
            ),
          ),
          const SizedBox(height: 14),
          _buildDataRow(
            'Nama Ayah',
            _formatOrangTua(anak.namaAyah, anak.statusAyah),
            isDark,
          ),
          _buildDataRow(
            'Nama Ibu',
            _formatOrangTua(anak.namaIbu, anak.statusIbu),
            isDark,
          ),
          _buildDataRow('Kampung / Domisili', anak.kampung ?? '-', isDark),
          if (anak.alamat != null)
            _buildDataRow('Alamat Detail', anak.alamat!, isDark),
        ],
      ),
    );
  }

  Widget _buildDataRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white54 : Colors.black54,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
