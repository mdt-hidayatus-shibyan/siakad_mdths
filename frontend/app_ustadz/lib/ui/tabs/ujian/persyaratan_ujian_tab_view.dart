import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:mdt_hidayatus_shibyan_mobile/ui/widgets/app_icon.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_helper.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../data/models/syarat_ujian_model.dart';
import '../../../providers/syarat_ujian_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/app_avatar.dart';

class PersyaratanUjianTabView extends StatefulWidget {
  const PersyaratanUjianTabView({super.key});

  @override
  State<PersyaratanUjianTabView> createState() =>
      _PersyaratanUjianTabViewState();
}

class _PersyaratanUjianTabViewState extends State<PersyaratanUjianTabView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SyaratUjianProvider>().fetchData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showBeriDispensasiDialog(MuridSyaratUjianItem murid) {
    HapticHelper.light();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark
        ? AppColors.primaryDark
        : AppColors.primaryLight;
    final onPrimaryColor = isDark
        ? AppColors.onPrimaryDark
        : AppColors.onPrimaryLight;
    final reasonCtrl = TextEditingController(
      text: 'Dispensasi Ujian dari Wali Ruangan',
    );
    final provider = context.read<SyaratUjianProvider>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: AppIcon(
                icon: HugeIcons.strokeRoundedSecurityCheck,
                color: primaryColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Beri Dispensasi Ujian',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Beri izin/dispensasi ujian untuk murid binaan:',
              style: TextStyle(
                fontSize: 12,
                color: isDark
                    ? const Color(0xFF8D9387)
                    : const Color(0xFF73796E),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${murid.nama} (${murid.nism})',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            if (murid.lockReason != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color:
                      (isDark ? AppColors.alphaBgDark : AppColors.alphaBgLight)
                          .withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color:
                        (isDark
                                ? AppColors.alphaTextDark
                                : AppColors.alphaTextLight)
                            .withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    AppIcon(
                      icon: HugeIcons.strokeRoundedSquareLock02,
                      size: 14,
                      color: isDark
                          ? AppColors.alphaTextDark
                          : AppColors.alphaTextLight,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        murid.lockReason!,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? AppColors.alphaTextDark
                              : AppColors.alphaTextLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (murid.hasPublishedTunggakanBreakdown) ...[
              const SizedBox(height: 8),
              _buildTunggakanBreakdown(murid, isDark),
            ],
            const SizedBox(height: 14),
            const Text(
              'Catatan / Alasan Dispensasi:',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: reasonCtrl,
              decoration: InputDecoration(
                hintText: 'Masukkan alasan pemberian dispensasi ujian...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
              maxLines: 2,
              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await provider.beriDispensasi(
                muridId: murid.muridId,
                alasanIzin: reasonCtrl.text.trim().isEmpty
                    ? 'Dispensasi Ujian dari Wali Ruangan'
                    : reasonCtrl.text.trim(),
              );

              if (!mounted) return;
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Dispensasi berhasil diberikan untuk ${murid.nama}. Akses input nilai murid telah terbuka.',
                    ),
                    backgroundColor: primaryColor,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      provider.errorMessage ?? 'Gagal memberikan dispensasi.',
                    ),
                    backgroundColor: AppColors.roseDanger,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: onPrimaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Beri Dispensasi'),
          ),
        ],
      ),
    );
  }

  void _showBatalkanDispensasiDialog(MuridSyaratUjianItem murid) {
    HapticHelper.light();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark
        ? AppColors.primaryDark
        : AppColors.primaryLight;
    final provider = context.read<SyaratUjianProvider>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (isDark ? AppColors.alphaBgDark : AppColors.alphaBgLight)
                    .withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: AppIcon(
                icon: HugeIcons.strokeRoundedCancelCircle,
                color: isDark
                    ? AppColors.alphaTextDark
                    : AppColors.alphaTextLight,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Batalkan Dispensasi?',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin membatalkan dispensasi ujian untuk murid ${murid.nama}? Status murid akan kembali terkunci jika masih memiliki kendala administrasi.',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await provider.batalkanDispensasi(
                muridId: murid.muridId,
              );

              if (!mounted) return;
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Dispensasi untuk ${murid.nama} berhasil dibatalkan.',
                    ),
                    backgroundColor: primaryColor,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      provider.errorMessage ?? 'Gagal membatalkan dispensasi.',
                    ),
                    backgroundColor: AppColors.roseDanger,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark
                  ? AppColors.alphaTextDark
                  : AppColors.alphaTextLight,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Batalkan Dispensasi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark
        ? AppColors.primaryDark
        : AppColors.primaryLight;
    final onPrimaryColor = isDark
        ? AppColors.onPrimaryDark
        : AppColors.onPrimaryLight;
    final provider = context.watch<SyaratUjianProvider>();

    if (provider.isLoading && provider.data == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: ShimmerLoadingList(count: 6, height: 76),
      );
    }

    if (provider.errorMessage != null && provider.data == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppIcon(
                icon: HugeIcons.strokeRoundedAlertCircle,
                size: 48,
                color: AppColors.roseDanger,
              ),
              const SizedBox(height: 12),
              Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => provider.fetchData(),
                icon: const AppIcon(icon: HugeIcons.strokeRoundedRefresh),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: onPrimaryColor,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.daftarRuangan.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => provider.fetchData(),
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            24,
            16,
            MediaQuery.of(context).padding.bottom + 12,
          ),
          children: [
            _buildBelumAdaRuanganEmptyState(
              context,
              isDark,
              primaryColor,
              onPrimaryColor,
              provider,
            ),
          ],
        ),
      );
    }

    final muridList = provider.filteredMuridList;
    final selectedUjian = provider.currentUjian;
    final isImni = selectedUjian?.tipeUjian.toUpperCase() == 'IMNI' ||
        selectedUjian?.namaUjian.toUpperCase().contains('IMNI') == true;

    return RefreshIndicator(
      onRefresh: () => provider.fetchData(),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          MediaQuery.of(context).padding.bottom + 12,
        ),
        children: [
          // ===================================================================
          // 1. FILTER RUANGAN KELAS & AGENDA UJIAN
          // ===================================================================
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppIcon(
                      icon: HugeIcons.strokeRoundedFilterHorizontal,
                      size: 18,
                      color: primaryColor,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Pilih Ruangan Kelas & Agenda Ujian',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Dropdown Ruangan Kelas
                DropdownButtonFormField<int>(
                  key: ValueKey('ruangan_${provider.selectedRuanganId}'),
                  initialValue: provider.selectedRuanganId,
                  decoration: const InputDecoration(
                    labelText: 'Ruangan Kelas',
                    prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedDoor01, size: 18),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  items: provider.daftarRuangan.map((r) {
                    return DropdownMenuItem<int>(
                      value: r.id,
                      child: Text(
                        '${r.namaRuangan} (${r.namaLevel})',
                        style: const TextStyle(fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      HapticHelper.light();
                      provider.selectRuangan(val);
                    }
                  },
                ),
                const SizedBox(height: 12),

                // Dropdown Agenda Ujian
                DropdownButtonFormField<int>(
                  key: ValueKey(
                    'ujian_${provider.selectedRuanganId}_${provider.selectedUjianId}',
                  ),
                  initialValue: provider.daftarUjian.any((u) => u.id == provider.selectedUjianId)
                      ? provider.selectedUjianId
                      : provider.currentUjian?.id,
                  decoration: const InputDecoration(
                    labelText: 'Agenda Ujian',
                    prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedBookOpen01, size: 18),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  items: provider.daftarUjian.map((u) {
                    return DropdownMenuItem<int>(
                      value: u.id,
                      child: Text(
                        '${u.namaUjian} (${u.semester})${u.isActive ? ' • Aktif' : ''}',
                        style: const TextStyle(fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      HapticHelper.light();
                      provider.selectUjian(val);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ===================================================================
          // 2. KONDISI EMPTY STATE JIKA BELUM ADA AGENDA UJIAN
          // ===================================================================
          if (provider.daftarUjian.isEmpty)
            _buildBelumAdaUjianEmptyState(context, isDark, provider)
          else ...[
            // Banner Mode Pantau Khusus IMNI
            if (isImni) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.amberAccent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.amberAccent.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    const AppIcon(
                      icon: HugeIcons.strokeRoundedView,
                      size: 20,
                      color: AppColors.amberAccent,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Mode Pantau Persyaratan: Pada ujian IMNI, pengelolaan dispensasi dan kelayakan peserta dikelola khusus oleh Panitia IMNI.',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? const Color(0xFFFFD54F)
                              : const Color(0xFFB78103),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // ===================================================================
            // 2. KETERANGAN STATUS RUANGAN & HAK AKSES USTADZ
            // ===================================================================
          if (provider.selectedRuanganId != null &&
              provider.selectedRuanganNama.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: provider.isWaliRuangan
                    ? primaryColor.withValues(alpha: isDark ? 0.15 : 0.08)
                    : AppColors.skyBlueAccent.withValues(
                        alpha: isDark ? 0.15 : 0.08,
                      ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: provider.isWaliRuangan
                      ? primaryColor.withValues(alpha: 0.3)
                      : AppColors.skyBlueAccent.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppIcon(
                    icon: provider.isWaliRuangan
                        ? HugeIcons.strokeRoundedSecurityCheck
                        : HugeIcons.strokeRoundedInformationCircle,
                    size: 18,
                    color: provider.isWaliRuangan
                        ? primaryColor
                        : AppColors.skyBlueAccent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                provider.isWaliRuangan
                                    ? 'Wali Ruangan: ${provider.selectedRuanganNama}'
                                    : 'Ruangan: ${provider.selectedRuanganNama}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: provider.isWaliRuangan
                                      ? primaryColor
                                      : AppColors.skyBlueAccent,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: provider.isWaliRuangan
                                    ? AppColors.amberAccent.withValues(
                                        alpha: 0.2,
                                      )
                                    : AppColors.skyBlueAccent.withValues(
                                        alpha: 0.2,
                                      ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                isImni
                                    ? '👁️ Mode Pantau'
                                    : (provider.isWaliRuangan
                                        ? '⭐ Wali Ruangan'
                                        : '📘 Pengajar'),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: provider.isWaliRuangan
                                      ? AppColors.amberAccent
                                      : AppColors.skyBlueAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          isImni
                              ? 'Ujian IMNI: Hak akses dispensasi dan kelayakan peserta dikelola khusus oleh Panitia IMNI melalui menu Kepanitiaan IMNI.'
                              : (provider.isWaliRuangan
                                  ? 'Anda adalah Wali Ruangan kelas ini. Anda memiliki hak penuh untuk memberikan atau membatalkan dispensasi ujian bagi murid.'
                                  : 'Wali Ruangan: ${provider.waliRuanganNama}. Pemberian izin/dispensasi ujian murid dikelola oleh Wali Ruangan.'),
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? const Color(0xFF8D9387)
                                : const Color(0xFF555555),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // ===================================================================
          // 3. STATISTIK RINGKASAN PERSYARATAN UJIAN
          // ===================================================================
          Row(
            children: [
              Expanded(
                child: _buildStatMiniCard(
                  label: 'Lunas',
                  count: provider.summary.lunas,
                  color: isDark
                      ? AppColors.hadirTextDark
                      : AppColors.hadirTextLight,
                  icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatMiniCard(
                  label: 'Dispensasi',
                  count: provider.summary.dispensasi,
                  color: isDark
                      ? AppColors.dispensasiTextDark
                      : AppColors.dispensasiTextLight,
                  icon: HugeIcons.strokeRoundedSecurityCheck,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatMiniCard(
                  label: 'Terkunci',
                  count: provider.summary.terkunci,
                  color: isDark
                      ? AppColors.alphaTextDark
                      : AppColors.alphaTextLight,
                  icon: HugeIcons.strokeRoundedSquareLock02,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ===================================================================
          // 4. SEARCH BAR & FILTER CHIP
          // ===================================================================
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Cari nama atau NISM murid...',
              prefixIcon: const AppIcon(icon: HugeIcons.strokeRoundedSearch01, size: 18),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const AppIcon(icon: HugeIcons.strokeRoundedCancel01, size: 16),
                      onPressed: () {
                        _searchController.clear();
                        provider.setSearchQuery('');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
            style: const TextStyle(fontSize: 13),
            onChanged: (val) => provider.setSearchQuery(val),
          ),
          const SizedBox(height: 10),

          // Filter Chips Status Syarat
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(
                  'Semua',
                  provider.summary.total,
                  provider,
                  primaryColor,
                  isDark,
                ),
                _buildFilterChip(
                  'Lunas',
                  provider.summary.lunas,
                  provider,
                  isDark ? AppColors.hadirTextDark : AppColors.hadirTextLight,
                  isDark,
                ),
                _buildFilterChip(
                  'Dispensasi',
                  provider.summary.dispensasi,
                  provider,
                  isDark
                      ? AppColors.dispensasiTextDark
                      : AppColors.dispensasiTextLight,
                  isDark,
                ),
                _buildFilterChip(
                  'Terkunci',
                  provider.summary.terkunci,
                  provider,
                  isDark ? AppColors.alphaTextDark : AppColors.alphaTextLight,
                  isDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ===================================================================
          // 5. DAFTAR MURID PERSYARATAN UJIAN
          // ===================================================================
          if (muridList.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  provider.searchQuery.isNotEmpty ||
                          provider.filterStatus != 'Semua'
                      ? 'Tidak ada murid yang cocok dengan filter.'
                      : 'Tidak ada data murid ditemukan.',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? const Color(0xFF8D9387)
                        : const Color(0xFF73796E),
                  ),
                ),
              ),
            )
          else
            ...muridList.map((m) {
              final isLunas = m.statusSyarat == 'Lunas';
              final isDispensasi = m.statusSyarat == 'Dispensasi';

              Color statusBgColor;
              Color statusTextColor;
              List<List<dynamic>> statusIcon;

              if (isLunas) {
                statusBgColor = isDark
                    ? AppColors.hadirBgDark
                    : AppColors.hadirBgLight;
                statusTextColor = isDark
                    ? AppColors.hadirTextDark
                    : AppColors.hadirTextLight;
                statusIcon = HugeIcons.strokeRoundedCheckmarkCircle02;
              } else if (isDispensasi) {
                statusBgColor = isDark
                    ? AppColors.dispensasiBgDark
                    : AppColors.dispensasiBgLight;
                statusTextColor = isDark
                    ? AppColors.dispensasiTextDark
                    : AppColors.dispensasiTextLight;
                statusIcon = HugeIcons.strokeRoundedSecurityCheck;
              } else {
                statusBgColor = isDark
                    ? AppColors.alphaBgDark
                    : AppColors.alphaBgLight;
                statusTextColor = isDark
                    ? AppColors.alphaTextDark
                    : AppColors.alphaTextLight;
                statusIcon = HugeIcons.strokeRoundedSquareLock02;
              }

              return GlassCard(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Baris 1: Avatar, Nama, NISM & Status Badge
                    Row(
                      children: [
                        AppAvatar(
                          radius: 18,
                          name: m.nama,
                          backgroundColor: statusBgColor,
                          textColor: statusTextColor,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.nama,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'NISM: ${m.nism} • ${m.jenisKelamin == 'L' ? 'Murid Putra' : 'Murid Putri'}',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isDark
                                      ? const Color(0xFF8D9387)
                                      : const Color(0xFF73796E),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: statusBgColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: statusTextColor.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppIcon(
                                icon: statusIcon,
                                size: 11,
                                color: statusTextColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                m.statusSyarat,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: statusTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Keterangan Rincian Status / Alasan
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: (isDark ? Colors.white : Colors.black)
                            .withValues(alpha: 0.03),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          AppIcon(
                            icon: m.isLocked
                                ? HugeIcons.strokeRoundedInformationCircle
                                : (m.hasDispensasi
                                      ? HugeIcons.strokeRoundedSecurityCheck
                                      : HugeIcons.strokeRoundedCheckmarkCircle01),
                            size: 13,
                            color: statusTextColor,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              m.hasDispensasi
                                  ? 'Dispensasi: ${m.alasanDispensasi ?? "Dispensasi Wali Ruangan"} • Oleh ${m.dispensasiOleh ?? "Wali Ruangan"}'
                                  : (m.isLocked
                                        ? 'Kendala: ${m.lockReason ?? "Menunggak Administrasi"}'
                                        : 'Status: Bebas tunggakan, syarat ujian terpenuhi.'),
                              style: TextStyle(
                                fontSize: 11,
                                color: m.isLocked
                                    ? (isDark
                                          ? AppColors.alphaTextDark
                                          : AppColors.alphaTextLight)
                                    : (m.hasDispensasi
                                          ? (isDark
                                                ? AppColors.dispensasiTextDark
                                                : AppColors.dispensasiTextLight)
                                          : (isDark
                                                ? const Color(0xFF8D9387)
                                                : const Color(0xFF73796E))),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Keterangan Tunggakan SPP & IMDA
                    if (m.hasPublishedTunggakanBreakdown) ...[
                      const SizedBox(height: 8),
                      _buildTunggakanBreakdown(m, isDark),
                    ],

                    // Tombol Aksi Dispensasi (Khusus Wali Ruangan non-IMNI)
                    if (isImni) ...[
                      if (m.isLocked) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Dispensasi dan kelayakan peserta IMNI dikelola khusus oleh Panitia IMNI.',
                          style: TextStyle(
                            fontSize: 10,
                            fontStyle: FontStyle.italic,
                            color: isDark
                                ? const Color(0xFF8D9387)
                                : const Color(0xFF73796E),
                          ),
                        ),
                      ],
                    ] else if (provider.isWaliRuangan) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (m.hasDispensasi)
                            OutlinedButton.icon(
                              onPressed: () => _showBatalkanDispensasiDialog(m),
                              icon: const AppIcon(icon: HugeIcons.strokeRoundedCancelCircle, size: 14),
                              label: const Text(
                                'Batalkan Dispensasi',
                                style: TextStyle(fontSize: 11),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: isDark
                                    ? AppColors.alphaTextDark
                                    : AppColors.alphaTextLight,
                                side: BorderSide(
                                  color: isDark
                                      ? AppColors.alphaTextDark
                                      : AppColors.alphaTextLight,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                            )
                          else if (m.isLocked)
                            ElevatedButton.icon(
                              onPressed: () => _showBeriDispensasiDialog(m),
                              icon: const AppIcon(
                                icon: HugeIcons.strokeRoundedSecurityCheck,
                                size: 14,
                              ),
                              label: const Text(
                                'Beri Dispensasi',
                                style: TextStyle(fontSize: 11),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: onPrimaryColor,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                        ],
                      ),
                    ] else if (m.isLocked) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Pemberian izin/dispensasi dikelola oleh Wali Ruangan (${provider.waliRuanganNama}).',
                        style: TextStyle(
                          fontSize: 10,
                          fontStyle: FontStyle.italic,
                          color: isDark
                              ? const Color(0xFF8D9387)
                              : const Color(0xFF73796E),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildBelumAdaRuanganEmptyState(
    BuildContext context,
    bool isDark,
    Color primaryColor,
    Color onPrimaryColor,
    SyaratUjianProvider provider,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      child: GlassCard(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: isDark ? 0.2 : 0.1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: AppIcon(
                icon: HugeIcons.strokeRoundedDoor01,
                size: 48,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Belum Ada Ruangan Kelas',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Anda belum memiliki ruangan kelas binaan atau belum ditugaskan sebagai Wali Ruangan aktif.',
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: isDark
                    ? const Color(0xFF8D9387)
                    : const Color(0xFF73796E),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => provider.fetchData(),
              icon: const AppIcon(icon: HugeIcons.strokeRoundedRefresh, size: 18),
              label: const Text('Muat Ulang Data'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: onPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBelumAdaUjianEmptyState(
    BuildContext context,
    bool isDark,
    SyaratUjianProvider provider,
  ) {
    final ruanganName = provider.selectedRuanganNama.isNotEmpty
        ? provider.selectedRuanganNama
        : 'Ruangan ini';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: (isDark ? AppColors.primaryDark : AppColors.primaryLight)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(24),
              ),
              child: AppIcon(
                icon: HugeIcons.strokeRoundedClock04,
                size: 48,
                color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Agenda Ujian Belum Dibuat',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Agenda ujian untuk $ruanganName belum dibuat oleh Administrator.',
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: isDark
                    ? const Color(0xFF8D9387)
                    : const Color(0xFF73796E),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatMiniCard({
    required String label,
    required int count,
    required Color color,
    required List<List<dynamic>> icon,
    required bool isDark,
  }) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIcon(icon: icon, size: 14, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? const Color(0xFF8D9387)
                        : const Color(0xFF73796E),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    int count,
    SyaratUjianProvider provider,
    Color chipColor,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = provider.filterStatus == label;

    final bgColor = isSelected
        ? chipColor.withValues(alpha: isDark ? 0.25 : 0.16)
        : (isDark
            ? colorScheme.surfaceContainerHigh
            : colorScheme.surfaceContainerHigh);

    final textColor = isSelected
        ? chipColor
        : (isDark
            ? colorScheme.onSurfaceVariant
            : colorScheme.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        showCheckmark: false,
        label: Text(
          '$label ($count)',
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: textColor,
          ),
        ),
        selected: isSelected,
        selectedColor: bgColor,
        backgroundColor: bgColor,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: isSelected
              ? BorderSide(color: chipColor.withValues(alpha: 0.35), width: 1)
              : BorderSide.none,
        ),
        onSelected: (_) {
          HapticHelper.light();
          provider.setFilterStatus(label);
        },
      ),
    );
  }

  Widget _buildTunggakanBreakdown(MuridSyaratUjianItem m, bool isDark) {
    final lunasColor = isDark
        ? AppColors.hadirTextDark
        : AppColors.hadirTextLight;
    final tunggakColor = isDark
        ? AppColors.alphaTextDark
        : AppColors.alphaTextLight;
    final subtleTextColor = isDark
        ? const Color(0xFF9EA59A)
        : const Color(0xFF666C62);

    final sppTitle = m.sppMenunggak
        ? 'Tunggakan SPP (${m.tunggakanSppBulanCount} bln)'
        : 'SPP Semester';
    final sppValue = m.sppMenunggak
        ? DateHelper.formatRupiah(m.tunggakanSppNominal)
        : 'Lunas';

    final imdaTitle = m.imdaLunas
        ? 'Iuran ${m.imdaLabel}'
        : 'Tunggakan ${m.imdaLabel}';
    final imdaValue = m.imdaLunas
        ? m.imdaStatus
        : (m.tunggakanImdaNominal > 0
              ? '${m.imdaStatus} (${DateHelper.formatRupiah(m.tunggakanImdaNominal)})'
              : m.imdaStatus);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.025),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (m.sppTerbit) ...[
            _buildTunggakanRow(
              icon: HugeIcons.strokeRoundedMoney02,
              label: sppTitle,
              value: sppValue,
              valueColor: m.sppMenunggak ? tunggakColor : lunasColor,
              labelColor: subtleTextColor,
            ),
            if (m.sppMenunggak && m.tunggakanSppBulan.isNotEmpty) ...[
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.only(left: 19),
                child: Text(
                  'Bulan: ${m.tunggakanSppBulan.join(', ')}',
                  style: TextStyle(fontSize: 10.5, color: subtleTextColor),
                ),
              ),
            ],
          ],
          if (m.sppTerbit && m.imdaTerbit) const SizedBox(height: 5),
          if (m.imdaTerbit)
            _buildTunggakanRow(
              icon: HugeIcons.strokeRoundedInvoice01,
              label: imdaTitle,
              value: imdaValue,
              valueColor: m.imdaLunas ? lunasColor : tunggakColor,
              labelColor: subtleTextColor,
            ),
          if (m.sppTerbit &&
              m.sppMenunggak &&
              m.imdaTerbit &&
              !m.imdaLunas &&
              m.totalTunggakanNominal > 0) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Divider(
                height: 1,
                color: (isDark ? Colors.white : Colors.black).withValues(
                  alpha: 0.08,
                ),
              ),
            ),
            _buildTunggakanRow(
              icon: HugeIcons.strokeRoundedWallet01,
              label: 'Total Tunggakan',
              value: DateHelper.formatRupiah(m.totalTunggakanNominal),
              valueColor: tunggakColor,
              labelColor: subtleTextColor,
              isBoldLabel: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTunggakanRow({
    required List<List<dynamic>> icon,
    required String label,
    required String value,
    required Color valueColor,
    required Color labelColor,
    bool isBoldLabel = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: AppIcon(icon: icon, size: 13, color: labelColor),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isBoldLabel ? FontWeight.w700 : FontWeight.w500,
              color: labelColor,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
