import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:mdt_hidayatus_shibyan_mobile/ui/widgets/app_icon.dart';
import 'package:provider/provider.dart';
import '../../../core/storage/storage_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/panitia_ikhtibar_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/panitia_ikhtibar_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/segmented_tab_bar.dart';
import '../../widgets/shimmer_loading.dart';
import 'detail_evaluasi_ikhtibar_screen.dart';

class EvaluasiIkhtibarScreen extends StatefulWidget {
  final String? initialTahap;

  const EvaluasiIkhtibarScreen({super.key, this.initialTahap});

  @override
  State<EvaluasiIkhtibarScreen> createState() => _EvaluasiIkhtibarScreenState();
}

class _EvaluasiIkhtibarScreenState extends State<EvaluasiIkhtibarScreen> {
  static const List<String> _tahapKeys = [
    'pra_acara',
    'saat_acara',
    'pasca_acara',
  ];

  static const Map<String, String> _tahapLabels = {
    'pra_acara': 'Pra Acara',
    'saat_acara': 'Saat Acara',
    'pasca_acara': 'Pasca Acara',
  };

  int? _previousLastSeenId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadEvaluasiAndMarkRead(applyInitialTahap: true);
    });
  }

  Future<void> _loadEvaluasiAndMarkRead({bool applyInitialTahap = false}) async {
    if (!mounted) return;
    final provider = context.read<PanitiaIkhtibarProvider>();
    final user = context.read<AuthProvider>().user;

    if (user != null && user.id > 0 && _previousLastSeenId == null) {
      final lastSeen =
          provider.lastSeenEvaluasiId ??
          await StorageService.getLastSeenEvaluasiId(user.id);
      if (mounted && lastSeen != null) {
        setState(() {
          _previousLastSeenId = lastSeen;
        });
      }
    }

    if (applyInitialTahap &&
        widget.initialTahap != null &&
        _tahapKeys.contains(widget.initialTahap)) {
      provider.setFilterEvaluasiTahapQuiet(widget.initialTahap!);
    }

    await provider.fetchEvaluasiList();

    if (mounted && user != null && user.id > 0 && provider.evaluasiData != null) {
      await provider.markEvaluasiAsRead(
        userId: user.id,
        latestId: provider.evaluasiData!.latestOtherId,
      );
    }
  }

  int _selectedTabIndex(String tahap) {
    final idx = _tahapKeys.indexOf(tahap);
    return idx >= 0 ? idx : 0;
  }

  Color _tahapColor(String tahap, Color primaryColor) {
    switch (tahap) {
      case 'pra_acara':
        return AppColors.skyBlueAccent;
      case 'saat_acara':
        return AppColors.amberAccent;
      case 'pasca_acara':
        return primaryColor;
      default:
        return primaryColor;
    }
  }

  List<List<dynamic>> _tahapIcon(String tahap) {
    switch (tahap) {
      case 'pra_acara':
        return HugeIcons.strokeRoundedCalendar04;
      case 'saat_acara':
        return HugeIcons.strokeRoundedParty;
      case 'pasca_acara':
        return HugeIcons.strokeRoundedCheckList;
      default:
        return HugeIcons.strokeRoundedComment02;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final provider = context.watch<PanitiaIkhtibarProvider>();
    final data = provider.evaluasiData;
    final summary = data?.summary;
    final items = provider.evaluasiItems;
    final canInput = data?.canInput ?? false;
    final selectedTab = _selectedTabIndex(provider.filterEvaluasiTahap);
    final mutedColor = isDark
        ? const Color(0xFF8D9387)
        : const Color(0xFF73796E);

    return Scaffold(
      appBar: CustomAppBar(
        titleText: 'Evaluasi Ikhtibar',
        subtitleText: data != null
            ? '${data.namaKegiatan} (${data.ikhtibarKe})'
            : 'Pra Acara, Saat Acara & Pasca Acara',
        showNotificationButton: false,
      ),
      floatingActionButton: canInput
          ? FloatingActionButton.extended(
              onPressed: () {
                HapticHelper.medium();
                _showFormEvaluasiSheet(
                  context: context,
                  provider: provider,
                  initialTahap: provider.filterEvaluasiTahap,
                );
              },
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              icon: const AppIcon(icon: HugeIcons.strokeRoundedCommentAdd01, size: 20),
              label: const Text(
                'Tambah Evaluasi',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            )
          : null,
      body: Column(
        children: [
          SegmentedTabBar(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            selectedIndex: selectedTab,
            onTabChanged: (index) {
              HapticHelper.light();
              provider.setFilterEvaluasiTahap(_tahapKeys[index]);
            },
            items: [
              SegmentedTabItem(
                activeIcon: HugeIcons.strokeRoundedCalendar04,
                inactiveIcon: HugeIcons.strokeRoundedCalendar04,
                label: 'Pra Acara',
                activeColor: primaryColor,
              ),
              SegmentedTabItem(
                activeIcon: HugeIcons.strokeRoundedParty,
                inactiveIcon: HugeIcons.strokeRoundedParty,
                label: 'Saat Acara',
                activeColor: primaryColor,
              ),
              SegmentedTabItem(
                activeIcon: HugeIcons.strokeRoundedCheckList,
                inactiveIcon: HugeIcons.strokeRoundedCheckList,
                label: 'Pasca Acara',
                activeColor: primaryColor,
              ),
            ],
          ),
          Expanded(
            child: ResponsiveCenter(
              maxWidth: 1140,
              child: RefreshIndicator(
                color: primaryColor,
                onRefresh: () => _loadEvaluasiAndMarkRead(),
                child: ListView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  8,
                  16,
                  (canInput ? 88 : 24) + MediaQuery.of(context).padding.bottom,
                ),
                children: [
                  if (provider.isLoadingEvaluasi && data == null)
                    const ShimmerLoadingList(count: 4, height: 110)
                  else if (provider.evaluasiError != null && data == null)
                    _buildErrorCard(provider, isDark, primaryColor)
                  else ...[
                    // 1. Kartu Ringkasan Tahap Evaluasi & Identitas Pengisi
                    if (data != null && summary != null) ...[
                      _buildSummaryCard(
                        data: data,
                        summary: summary,
                        primaryColor: primaryColor,
                        mutedColor: mutedColor,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 12),

                      // 2. Filter BPH / Divisi
                      _buildFilterCard(
                        provider: provider,
                        divisiList: data.daftarDivisi,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 12),
                    ],

                    if (provider.isLoadingEvaluasi)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: LinearProgressIndicator(
                          minHeight: 2,
                          color: primaryColor,
                          backgroundColor: primaryColor.withValues(alpha: 0.15),
                        ),
                      ),

                    // 3. Info akses khusus bila Anggota Divisi (read-only)
                    if (data != null && !canInput)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.amberAccent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.amberAccent.withValues(
                              alpha: 0.35,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            const AppIcon(
                              icon: HugeIcons.strokeRoundedInformationCircle,
                              size: 18,
                              color: AppColors.amberAccent,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Mode Lihat: Pengisian catatan evaluasi khusus untuk BPH dan Koordinator Divisi.',
                                style: TextStyle(
                                  fontSize: 11.5,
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

                    // 4. Daftar Catatan Evaluasi pada Tahap Terpilih
                    if (items.isEmpty)
                      _buildEmptyCard(
                        tahapLabel:
                            _tahapLabels[provider.filterEvaluasiTahap] ??
                            'Tahap Ini',
                        canInput: canInput,
                        primaryColor: primaryColor,
                        mutedColor: mutedColor,
                        onAdd: () => _showFormEvaluasiSheet(
                          context: context,
                          provider: provider,
                          initialTahap: provider.filterEvaluasiTahap,
                        ),
                      )
                    else
                      LayoutBuilder(
                        builder: (ctx, box) {
                          final cols = ResponsiveLayout.gridColumns(
                            box.maxWidth,
                            minCardWidth: 380,
                            maxColumns: 2,
                          );
                          return ResponsiveCardGrid(
                            columns: cols,
                            rowSpacing: 10,
                            columnSpacing: 12,
                            children: items
                                .map(
                                  (item) => _buildEvaluasiCard(
                                    context: context,
                                    provider: provider,
                                    item: item,
                                    primaryColor: primaryColor,
                                    mutedColor: mutedColor,
                                    isDark: isDark,
                                  ),
                                )
                                .toList(),
                          );
                        },
                      ),
                  ],
                ],
              ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required EvaluasiIkhtibarResponse data,
    required EvaluasiIkhtibarSummary summary,
    required Color primaryColor,
    required Color mutedColor,
    required bool isDark,
  }) {
    final roleLabel = data.isBph
        ? 'BPH • ${data.userJabatan}'
        : (data.userNamaDivisi != null && data.userNamaDivisi!.isNotEmpty
              ? '${data.userJabatan} • ${data.userNamaDivisi}'
              : data.userJabatan);

    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AppIcon(
                  icon: HugeIcons.strokeRoundedComment02,
                  size: 18,
                  color: primaryColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ringkasan Catatan Evaluasi',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      roleLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${summary.total} Total',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStageStatBox(
                  label: 'Pra Acara',
                  count: summary.praAcara,
                  color: AppColors.skyBlueAccent,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStageStatBox(
                  label: 'Saat Acara',
                  count: summary.saatAcara,
                  color: AppColors.amberAccent,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStageStatBox(
                  label: 'Pasca Acara',
                  count: summary.pascaAcara,
                  color: primaryColor,
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStageStatBox({
    required String label,
    required int count,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFFBCC4B6) : const Color(0xFF555B50),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterCard({
    required PanitiaIkhtibarProvider provider,
    required List<EvaluasiDivisiOption> divisiList,
    required bool isDark,
  }) {
    final currentVal = provider.filterEvaluasiDivisiId;
    final validVal =
        (currentVal == null ||
            currentVal == -1 ||
            currentVal == -2 ||
            divisiList.any((d) => d.id == currentVal))
        ? currentVal
        : null;

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: DropdownButtonFormField<int?>(
        key: ValueKey('eval_divisi_$validVal'),
        initialValue: validVal,
        decoration: const InputDecoration(
          labelText: 'Filter Pengisi / Divisi',
          prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedFilterHorizontal, size: 18),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          border: InputBorder.none,
        ),
        items: [
          const DropdownMenuItem<int?>(
            value: null,
            child: Text(
              'Semua (BPH, Divisi & Ustadz)',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          const DropdownMenuItem<int?>(
            value: -1,
            child: Text(
              'Khusus BPH',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          const DropdownMenuItem<int?>(
            value: -2,
            child: Text(
              'Dewan Ustadz (Non-Panitia)',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          ...divisiList.map(
            (d) => DropdownMenuItem<int?>(
              value: d.id,
              child: Text(
                d.namaDivisi,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
        onChanged: (val) {
          HapticHelper.light();
          provider.setFilterEvaluasiDivisi(val);
        },
      ),
    );
  }

  Widget _buildEvaluasiCard({
    required BuildContext context,
    required PanitiaIkhtibarProvider provider,
    required EvaluasiIkhtibarItem item,
    required Color primaryColor,
    required Color mutedColor,
    required bool isDark,
  }) {
    final badgeColor = item.kelompokPengisi == 'BPH'
        ? primaryColor
        : (item.kelompokPengisi == 'Divisi'
              ? AppColors.skyBlueAccent
              : const Color(0xFF8B5CF6));
    final stageColor = _tahapColor(item.tahap, primaryColor);
    final roleBadgeText =
        (item.namaDivisi != null && item.namaDivisi!.isNotEmpty)
        ? '${item.jabatanPengisi} • ${item.namaDivisi}'
        : (item.kelompokPengisi == 'Ustadz'
              ? item.jabatanPengisi
              : '${item.kelompokPengisi} • ${item.jabatanPengisi}');

    final hasSaran =
        item.saranPerbaikan != null && item.saranPerbaikan!.isNotEmpty;
    final isNewItem =
        !item.isOwner &&
        _previousLastSeenId != null &&
        item.id > _previousLastSeenId!;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161F16) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isNewItem
              ? AppColors.roseDanger.withValues(alpha: 0.45)
              : (isDark
                    ? Colors.white10
                    : Colors.black.withValues(alpha: 0.06)),
          width: isNewItem ? 1.4 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            HapticHelper.light();
            ResponsiveLayout.openFormScreen(
              context,
              maxWidth: 600,
              builder: (_) => DetailEvaluasiIkhtibarScreen(
                initialItem: item,
                onEdit: (detailCtx, latestItem) {
                  _showFormEvaluasiSheet(
                    context: detailCtx,
                    provider: provider,
                    initialTahap: latestItem.tahap,
                    editingItem: latestItem,
                  );
                },
                onDelete: (detailCtx, latestItem) =>
                    _confirmDeleteEvaluasi(detailCtx, provider, latestItem),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Badge Divisi/BPH + Tahap + Menu Aksi
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (isNewItem)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3.5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.roseDanger,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'BARU',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: badgeColor.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Text(
                              roleBadgeText,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: badgeColor,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              color: stageColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppIcon(
                                  icon: _tahapIcon(item.tahap),
                                  size: 11,
                                  color: stageColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  item.tahapLabel,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: stageColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (item.canEdit)
                      PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: AppIcon(
                          icon: HugeIcons.strokeRoundedMoreVertical,
                          size: 18,
                          color: mutedColor,
                        ),
                        onSelected: (action) {
                          if (action == 'edit') {
                            _showFormEvaluasiSheet(
                              context: context,
                              provider: provider,
                              initialTahap: item.tahap,
                              editingItem: item,
                            );
                          } else if (action == 'delete') {
                            _confirmDeleteEvaluasi(context, provider, item);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                AppIcon(icon: HugeIcons.strokeRoundedPencilEdit01, size: 16),
                                SizedBox(width: 8),
                                Text(
                                  'Edit Evaluasi',
                                  style: TextStyle(fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                AppIcon(
                                  icon: HugeIcons.strokeRoundedDelete02,
                                  size: 16,
                                  color: AppColors.roseDanger,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Hapus',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.roseDanger,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                // Judul Evaluasi (Ringkas maks 2 baris)
                Text(
                  item.judul,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),

                // Pratinjau Isi Catatan (Ringkas maks 2 baris agar card pendek)
                Text(
                  item.catatanEvaluasi,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.78)
                        : Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                // Indikator ringkas bila ada saran perbaikan
                if (hasSaran) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      AppIcon(
                        icon: HugeIcons.strokeRoundedIdea01,
                        size: 12,
                        color: primaryColor,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Saran: ${item.saranPerbaikan!}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 10),
                const Divider(height: 1),
                const SizedBox(height: 8),

                // Footer Penginput, Tanggal & Lihat Detail
                Row(
                  children: [
                    AppIcon(
                      icon: HugeIcons.strokeRoundedUser,
                      size: 13,
                      color: mutedColor,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${item.penginputNama} • ${item.tanggalEvaluasiLabel}',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: mutedColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Detail',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    AppIcon(
                      icon: HugeIcons.strokeRoundedArrowRight01,
                      size: 15,
                      color: primaryColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyCard({
    required String tahapLabel,
    required bool canInput,
    required Color primaryColor,
    required Color mutedColor,
    required VoidCallback onAdd,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          AppIcon(
            icon: HugeIcons.strokeRoundedComment02,
            size: 46,
            color: primaryColor.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 12),
          Text(
            'Belum Ada Evaluasi $tahapLabel',
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            canInput
                ? 'Tambahkan catatan kendala, jalannya kegiatan, atau saran perbaikan untuk tahap $tahapLabel.'
                : 'Belum ada catatan evaluasi yang ditulis oleh BPH maupun Koordinator Divisi pada tahap $tahapLabel.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: mutedColor),
          ),
          if (canInput) ...[
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: onAdd,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const AppIcon(icon: HugeIcons.strokeRoundedAdd01, size: 18),
              label: Text('Isi Evaluasi $tahapLabel'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildErrorCard(
    PanitiaIkhtibarProvider provider,
    bool isDark,
    Color primaryColor,
  ) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const AppIcon(
            icon: HugeIcons.strokeRoundedAlertCircle,
            size: 44,
            color: AppColors.roseDanger,
          ),
          const SizedBox(height: 10),
          Text(
            provider.evaluasiError ?? 'Gagal memuat data evaluasi.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () => provider.fetchEvaluasiList(),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            icon: const AppIcon(icon: HugeIcons.strokeRoundedRefresh, size: 18),
            label: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  void _showFormEvaluasiSheet({
    required BuildContext context,
    required PanitiaIkhtibarProvider provider,
    required String initialTahap,
    EvaluasiIkhtibarItem? editingItem,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final messenger = ScaffoldMessenger.of(context);
    final evalData = provider.evaluasiData;
    final isBph = evalData?.isBph ?? false;
    final divisiList = evalData?.daftarDivisi ?? [];

    String selectedTahap = editingItem?.tahap ?? initialTahap;
    int? selectedDivisiId = editingItem != null
        ? editingItem.divisiId
        : (isBph ? null : evalData?.userDivisiId);

    final judulCtrl = TextEditingController(text: editingItem?.judul ?? '');
    final catatanCtrl = TextEditingController(
      text: editingItem?.catatanEvaluasi ?? '',
    );
    final saranCtrl = TextEditingController(
      text: editingItem?.saranPerbaikan ?? '',
    );
    bool isSubmitting = false;

    ResponsiveLayout.openFormSheet(
      context,
      maxWidth: 580,
      backgroundColor: isDark ? const Color(0xFF161F16) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (innerCtx, setSheetState) {
            final bottomInset = MediaQuery.of(innerCtx).viewInsets.bottom;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                20 + bottomInset + MediaQuery.of(innerCtx).padding.bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white24 : Colors.black12,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: primaryColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: AppIcon(
                            icon: editingItem != null
                                ? HugeIcons.strokeRoundedNoteEdit
                                : HugeIcons.strokeRoundedCommentAdd01,
                            color: primaryColor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                editingItem != null
                                    ? 'Edit Catatan Evaluasi'
                                    : 'Tambah Catatan Evaluasi',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                evalData?.userKelompok == 'BPH'
                                    ? 'Pengisi: BPH (${evalData?.userJabatan ?? "-"})'
                                    : (evalData?.userNamaDivisi != null &&
                                              evalData!.userNamaDivisi!.isNotEmpty
                                          ? 'Pengisi: ${evalData.userJabatan} (${evalData.userNamaDivisi})'
                                          : 'Pengisi: ${evalData?.userJabatan ?? "Dewan Ustadz"}'),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Pilih Tahap Evaluasi
                    const Text(
                      'Tahap Pelaksanaan',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: _tahapKeys.map((key) {
                        final isSelected = selectedTahap == key;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: key == _tahapKeys.last ? 0 : 6,
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () {
                                HapticHelper.light();
                                setSheetState(() => selectedTahap = key);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 9,
                                  horizontal: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? primaryColor
                                      : (isDark
                                            ? Colors.white.withValues(
                                                alpha: 0.06,
                                              )
                                            : Colors.black.withValues(
                                                alpha: 0.04,
                                              )),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected
                                        ? primaryColor
                                        : (isDark
                                              ? Colors.white12
                                              : Colors.black12),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  _tahapLabels[key]!,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? Colors.white
                                        : (isDark
                                              ? Colors.white70
                                              : Colors.black87),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    // Bidang / Divisi Sasaran Evaluasi (Opsional untuk semua Ustadz & Panitia)
                    if (divisiList.isNotEmpty) ...[
                      DropdownButtonFormField<int?>(
                        initialValue:
                            (selectedDivisiId == null ||
                                divisiList.any((d) => d.id == selectedDivisiId))
                            ? selectedDivisiId
                            : null,
                        decoration: InputDecoration(
                          labelText: 'Bidang / Divisi Terkait (Opsional)',
                          prefixIcon: const AppIcon(
                            icon: HugeIcons.strokeRoundedHierarchySquare02,
                            size: 18,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text(
                              'Umum / Panitia Ikhtibar (BPH)',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                          ...divisiList.map(
                            (d) => DropdownMenuItem<int?>(
                              value: d.id,
                              child: Text(
                                d.namaDivisi,
                                style: const TextStyle(fontSize: 13),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          setSheetState(() => selectedDivisiId = val);
                        },
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Judul Topik Evaluasi
                    TextField(
                      controller: judulCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      maxLength: 200,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        labelText: 'Judul / Topik Evaluasi *',
                        hintText:
                            'Contoh: Kesiapan Panggung & Sound System',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Uraian Catatan Evaluasi
                    TextField(
                      controller: catatanCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: 4,
                      maxLength: 3000,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        labelText: 'Catatan Evaluasi Jalannya Ikhtibar *',
                        hintText:
                            'Tuliskan kondisi lapangan, kendala, atau hal yang perlu dicatat...',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Saran Perbaikan (Opsional)
                    TextField(
                      controller: saranCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: 3,
                      maxLength: 2000,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        labelText: 'Saran / Rekomendasi Perbaikan (Opsional)',
                        hintText:
                            'Usulan solusi untuk perbaikan Ikhtibar berikutnya...',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                    const SizedBox(height: 14),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                final judul = judulCtrl.text.trim();
                                final catatan = catatanCtrl.text.trim();
                                if (judul.isEmpty || catatan.isEmpty) {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: const Text(
                                        'Judul dan Catatan Evaluasi wajib diisi.',
                                      ),
                                      backgroundColor: AppColors.roseDanger,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                setSheetState(() => isSubmitting = true);
                                final ok = editingItem != null
                                    ? await provider.updateEvaluasi(
                                        id: editingItem.id,
                                        tahap: selectedTahap,
                                        judul: judul,
                                        catatanEvaluasi: catatan,
                                        saranPerbaikan: saranCtrl.text.trim(),
                                        divisiId: selectedDivisiId,
                                      )
                                    : await provider.simpanEvaluasi(
                                        tahap: selectedTahap,
                                        judul: judul,
                                        catatanEvaluasi: catatan,
                                        saranPerbaikan: saranCtrl.text.trim(),
                                        divisiId: selectedDivisiId,
                                      );

                                if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                                if (!mounted) return;

                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ok
                                          ? (editingItem != null
                                                ? 'Catatan evaluasi berhasil diperbarui.'
                                                : 'Catatan evaluasi berhasil ditambahkan.')
                                          : (provider.evaluasiError ??
                                                'Gagal menyimpan catatan evaluasi.'),
                                    ),
                                    backgroundColor: ok
                                        ? AppColors.hadirTextLight
                                        : AppColors.roseDanger,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                editingItem != null
                                    ? 'Simpan Perubahan'
                                    : 'Simpan Catatan Evaluasi',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<bool> _confirmDeleteEvaluasi(
    BuildContext context,
    PanitiaIkhtibarProvider provider,
    EvaluasiIkhtibarItem item,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Hapus Catatan Evaluasi?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Catatan evaluasi "${item.judul}" akan dihapus permanen.',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.roseDanger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return false;
    final ok = await provider.hapusEvaluasi(item.id);
    if (!mounted) return ok;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Catatan evaluasi berhasil dihapus.'
              : (provider.evaluasiError ??
                    'Gagal menghapus catatan evaluasi.'),
        ),
        backgroundColor: ok ? AppColors.amberAccent : AppColors.roseDanger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
    return ok;
  }
}
