import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../data/models/murid_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/murid_provider.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/shimmer_loading.dart';

class AnggotaRuanganScreen extends StatefulWidget {
  final int? ruanganId;
  const AnggotaRuanganScreen({super.key, this.ruanganId});

  @override
  State<AnggotaRuanganScreen> createState() => _AnggotaRuanganScreenState();
}

class _AnggotaRuanganScreenState extends State<AnggotaRuanganScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _filterType = 'SEMUA'; // SEMUA | L | P | YATIM | NONAKTIF

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MuridProvider>().fetchMuridRuangan(
        ruanganId: widget.ruanganId,
      );
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _formatWaNumber(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('0')) {
      return '62${digits.substring(1)}';
    }
    return digits;
  }

  Future<void> _openWhatsApp(String phone) async {
    final normalized = _formatWaNumber(phone);
    if (normalized.isEmpty) return;
    final uri = Uri.parse('https://wa.me/$normalized');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showFullPhotoDialog(
    BuildContext context,
    String? imageUrl,
    String name,
  ) {
    HapticHelper.medium();
    final resolvedUrl = ApiClient.resolveImageUrl(imageUrl);
    if (resolvedUrl == null || resolvedUrl.isEmpty) return;

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black.withValues(alpha: 0.92),
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: InteractiveViewer(
                  panEnabled: true,
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: Image.network(
                    resolvedUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 220,
                      color: Colors.white10,
                      child: const Center(
                        child: Text(
                          'Gagal memuat foto',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ),
                    ),
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 220,
                        color: Colors.white10,
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Cubit layar untuk memperbesar (Zoom)',
                style: TextStyle(color: Colors.white60, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailMurid(MuridModel murid) {
    HapticHelper.light();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final isDark = theme.brightness == Brightness.dark;
        final colorScheme = theme.colorScheme;
        final primaryColor = isDark
            ? AppColors.primaryDark
            : AppColors.primaryLight;

        final alamatLengkap = [
          if (murid.alamat != null && murid.alamat!.trim().isNotEmpty)
            murid.alamat!.trim(),
          if (murid.kampung != null && murid.kampung!.trim().isNotEmpty)
            'Kp. ${murid.kampung!.trim()}',
        ].join(', ');

        return Container(
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.surfaceContainerLowDark
                : AppColors.surfaceContainerLowLight,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            28 + MediaQuery.of(ctx).padding.bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF43483E)
                          : const Color(0xFFC3C8BC),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Stack(
                      children: [
                        AppAvatar(
                          radius: 34,
                          name: murid.namaLengkap,
                          imageUrl: murid.foto,
                          shape: BoxShape.rectangle,
                          borderRadius: BorderRadius.circular(16),
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          cacheDimension: 250,
                          onTap: murid.foto != null
                              ? () => _showFullPhotoDialog(
                                  context,
                                  murid.foto,
                                  murid.namaLengkap,
                                )
                              : null,
                        ),
                        if (murid.foto != null)
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: GestureDetector(
                              onTap: () => _showFullPhotoDialog(
                                context,
                                murid.foto,
                                murid.namaLengkap,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: primaryColor.withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.fullscreen_rounded,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            murid.namaLengkap,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (murid.namaPanggilan != null &&
                              murid.namaPanggilan!.trim().isNotEmpty)
                            Text(
                              'Panggilan: ${murid.namaPanggilan}',
                              style: TextStyle(
                                fontSize: 12,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              _buildBadge(
                                label: murid.jenisKelamin.toUpperCase() == 'L'
                                    ? 'Murid Putra'
                                    : 'Murid Putri',
                                bg: isDark
                                    ? AppColors.surfaceContainerHighDark
                                    : AppColors.surfaceContainerHighLight,
                                fg: primaryColor,
                              ),
                              if (!murid.isAktif)
                                _buildBadge(
                                  label: murid.statusLabel,
                                  bg: AppColors.roseDanger.withValues(
                                    alpha: isDark ? 0.24 : 0.12,
                                  ),
                                  fg: isDark
                                      ? const Color(0xFFFCA5A5)
                                      : AppColors.roseDanger,
                                ),
                              if (murid.isSekretarisRuangan)
                                _buildBadge(
                                  label: 'Sekretaris Ruangan',
                                  bg: const Color(
                                    0xFF0284C7,
                                  ).withValues(alpha: isDark ? 0.24 : 0.12),
                                  fg: isDark
                                      ? const Color(0xFF7DD3FC)
                                      : const Color(0xFF0369A1),
                                ),
                              if (murid.isYatim)
                                _buildBadge(
                                  label: 'Yatim / Piatu',
                                  bg: isDark
                                      ? const Color(0xFF382305)
                                      : const Color(0xFFFEF3C7),
                                  fg: AppColors.amberAccent,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Divider(height: 1),
                const SizedBox(height: 14),

                _buildDetailRow('NISM', murid.nism, colorScheme),
                if (murid.nisn != null && murid.nisn!.isNotEmpty)
                  _buildDetailRow('NISN', murid.nisn!, colorScheme),
                if (murid.tempatLahir != null || murid.tanggalLahir != null)
                  _buildDetailRow(
                    'TTL',
                    '${murid.tempatLahir ?? "-"}, ${murid.tanggalLahir ?? "-"}',
                    colorScheme,
                  ),
                if (alamatLengkap.isNotEmpty)
                  _buildDetailRow('Alamat', alamatLengkap, colorScheme),
                _buildDetailRow(
                  'Nama Ayah',
                  '${murid.namaAyah ?? "-"} (${murid.statusAyah ?? "Hidup"})',
                  colorScheme,
                ),
                _buildDetailRow(
                  'Nama Ibu',
                  '${murid.namaIbu ?? "-"} (${murid.statusIbu ?? "Hidup"})',
                  colorScheme,
                ),
                if (murid.noHpWali != null && murid.noHpWali!.trim().isNotEmpty)
                  _buildDetailRow(
                    'No. WA Wali',
                    murid.noHpWali!.trim(),
                    colorScheme,
                    trailing: TextButton.icon(
                      onPressed: () => _openWhatsApp(murid.noHpWali!),
                      icon: const Icon(Icons.chat_rounded, size: 15),
                      label: const Text(
                        'Chat WA',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ),
                if (murid.isSekretarisRuangan &&
                    murid.noHpSekretaris != null &&
                    murid.noHpSekretaris!.trim().isNotEmpty)
                  _buildDetailRow(
                    'WA Sekretaris',
                    murid.noHpSekretaris!.trim(),
                    colorScheme,
                  ),
                _buildDetailRow(
                  'Status Murid',
                  murid.isAktif
                      ? 'Aktif'
                      : 'Tidak Aktif (Alasan/Status: ${murid.status})',
                  colorScheme,
                  valueColor: murid.isAktif ? null : AppColors.roseDanger,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBadge({
    required String label,
    required Color bg,
    required Color fg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: fg),
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value,
    ColorScheme colorScheme, {
    Widget? trailing,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 108,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final provider = context.watch<MuridProvider>();
    final authUser = context.watch<AuthProvider>().user;

    final query = _searchQuery.trim().toLowerCase();
    final filteredMurids = provider.muridList.where((m) {
      final matchesSearch =
          query.isEmpty ||
          m.namaLengkap.toLowerCase().contains(query) ||
          m.nism.toLowerCase().contains(query) ||
          (m.namaPanggilan?.toLowerCase().contains(query) ?? false);

      final matchesFilter = switch (_filterType) {
        'L' => m.jenisKelamin.toUpperCase() == 'L',
        'P' => m.jenisKelamin.toUpperCase() == 'P',
        'YATIM' => m.isYatim,
        'NONAKTIF' => !m.isAktif,
        _ => true,
      };

      return matchesSearch && matchesFilter;
    }).toList();

    final roomSubtitle =
        provider.namaRuangan.isNotEmpty &&
            provider.namaRuangan != 'Ruangan Binaan'
        ? provider.namaRuangan
        : (authUser?.ruanganSekretaris ?? 'Ruangan Binaan');

    return Scaffold(
      appBar: CustomAppBar(
        titleText: 'Anggota Ruangan',
        subtitleText: roomSubtitle,
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<MuridProvider>().fetchMuridRuangan(
          ruanganId: widget.ruanganId,
        ),
        color: primaryColor,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            14,
            16,
            40 + MediaQuery.of(context).padding.bottom,
          ),
          children: [
            // Ringkasan Ruangan & Statistik
            GlassCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.groups_rounded,
                          color: primaryColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              provider.level != null &&
                                      provider.level!.isNotEmpty
                                  ? '$roomSubtitle (${provider.level})'
                                  : roomSubtitle,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Wali Ruangan: ${provider.waliRuangan ?? authUser?.waliRuanganNama ?? '-'}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildStatPill(
                        label: 'Aktif',
                        value: '${provider.totalAktif}',
                        color: primaryColor,
                        isDark: isDark,
                      ),
                      const SizedBox(width: 8),
                      _buildStatPill(
                        label: 'Putra',
                        value: '${provider.totalPutra}',
                        color: const Color(0xFF0284C7),
                        isDark: isDark,
                      ),
                      const SizedBox(width: 8),
                      _buildStatPill(
                        label: 'Putri',
                        value: '${provider.totalPutri}',
                        color: const Color(0xFFDB2777),
                        isDark: isDark,
                      ),
                      if (provider.totalTidakAktif > 0) ...[
                        const SizedBox(width: 8),
                        _buildStatPill(
                          label: 'Non-Aktif',
                          value: '${provider.totalTidakAktif}',
                          color: AppColors.roseDanger,
                          isDark: isDark,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Search Bar
            TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Cari nama santri / panggilan / NISM...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 14,
                ),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
            const SizedBox(height: 10),

            // Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip(
                    keyVal: 'SEMUA',
                    label: 'Semua (${provider.muridList.length})',
                    colorScheme: colorScheme,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    keyVal: 'L',
                    label: 'Putra (${provider.totalPutra})',
                    colorScheme: colorScheme,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    keyVal: 'P',
                    label: 'Putri (${provider.totalPutri})',
                    colorScheme: colorScheme,
                  ),
                  if (provider.totalYatim > 0) ...[
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      keyVal: 'YATIM',
                      label: 'Yatim (${provider.totalYatim})',
                      colorScheme: colorScheme,
                    ),
                  ],
                  if (provider.totalTidakAktif > 0) ...[
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      keyVal: 'NONAKTIF',
                      label: 'Tidak Aktif (${provider.totalTidakAktif})',
                      colorScheme: colorScheme,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daftar Anggota Ruangan',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
                ),
                Text(
                  '${filteredMurids.length} Murid',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (provider.isLoading && provider.muridList.isEmpty)
              const ShimmerLoadingList(count: 6, height: 74)
            else if (provider.errorMessage != null &&
                provider.muridList.isEmpty)
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.roseDanger,
                      size: 36,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      provider.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => context
                          .read<MuridProvider>()
                          .fetchMuridRuangan(ruanganId: widget.ruanganId),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              )
            else if (filteredMurids.isEmpty)
              EmptyStateView(
                icon: Icons.person_search_rounded,
                title: 'Tidak Ada Murid Ditemukan',
                description: _searchQuery.isNotEmpty
                    ? 'Coba ubah kata kunci pencarian atau filter gender.'
                    : 'Belum ada data murid aktif pada ruangan ini.',
              )
            else
              ...filteredMurids.map((murid) {
                final isPutra = murid.jenisKelamin.toUpperCase() == 'L';
                final isNonAktif = !murid.isAktif;
                return GlassCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(13),
                  customBgColor: isNonAktif
                      ? AppColors.roseDanger.withValues(
                          alpha: isDark ? 0.10 : 0.04,
                        )
                      : null,
                  customBorderColor: isNonAktif
                      ? AppColors.roseDanger.withValues(
                          alpha: isDark ? 0.35 : 0.24,
                        )
                      : null,
                  onTap: () => _showDetailMurid(murid),
                  child: Row(
                    children: [
                      Opacity(
                        opacity: isNonAktif ? 0.72 : 1.0,
                        child: AppAvatar(
                          radius: 23,
                          name: murid.namaLengkap,
                          imageUrl: murid.foto,
                          shape: BoxShape.rectangle,
                          borderRadius: BorderRadius.circular(13),
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          cacheDimension: 120,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              murid.namaLengkap,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isNonAktif
                                    ? colorScheme.onSurfaceVariant
                                    : null,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'NISM: ${murid.nism} • ${isPutra ? "Putra" : "Putri"}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (isNonAktif || murid.isSekretarisRuangan) ...[
                              const SizedBox(height: 5),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  if (isNonAktif)
                                    _buildBadge(
                                      label: 'Tidak Aktif • ${murid.status}',
                                      bg: AppColors.roseDanger.withValues(
                                        alpha: isDark ? 0.24 : 0.12,
                                      ),
                                      fg: isDark
                                          ? const Color(0xFFFCA5A5)
                                          : AppColors.roseDanger,
                                    ),
                                  if (murid.isSekretarisRuangan)
                                    _buildBadge(
                                      label: 'Sekretaris Ruangan',
                                      bg: const Color(0xFF0284C7).withValues(
                                        alpha: isDark ? 0.24 : 0.12,
                                      ),
                                      fg: isDark
                                          ? const Color(0xFF7DD3FC)
                                          : const Color(0xFF0369A1),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (murid.isYatim) ...[
                        const SizedBox(width: 6),
                        _buildBadge(
                          label: 'Yatim',
                          bg: isDark
                              ? const Color(0xFF382305)
                              : const Color(0xFFFEF3C7),
                          fg: AppColors.amberAccent,
                        ),
                      ],
                      const SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildStatPill({
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.16 : 0.09),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String keyVal,
    required String label,
    required ColorScheme colorScheme,
  }) {
    final isSelected = _filterType == keyVal;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
        ),
      ),
      selected: isSelected,
      onSelected: (_) {
        HapticHelper.selection();
        setState(() => _filterType = keyVal);
      },
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
