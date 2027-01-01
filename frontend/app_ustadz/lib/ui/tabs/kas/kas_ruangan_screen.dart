import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:mdt_hidayatus_shibyan_mobile/ui/widgets/app_icon.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_helper.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/kas_ruangan_model.dart';
import '../../../providers/kas_provider.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/segmented_tab_bar.dart';
import '../../widgets/shimmer_loading.dart';

class KasRuanganScreen extends StatefulWidget {
  const KasRuanganScreen({super.key});

  @override
  State<KasRuanganScreen> createState() => _KasRuanganScreenState();
}

class _KasRuanganScreenState extends State<KasRuanganScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filterStatus = 'Semua';
  String _searchQuery = '';
  int? _selectedRuanganId;
  int _riwayatTabType = 0;
  String _filterKategoriPengeluaran = 'Semua';
  String _searchPengeluaranQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadData() {
    final kas = context.read<KasProvider>();
    kas.fetchRingkasan(ruanganId: _selectedRuanganId);
    kas.fetchRiwayatSetoran(ruanganId: _selectedRuanganId);
    kas.fetchRiwayatPengeluaran(ruanganId: _selectedRuanganId);
    kas.fetchPengaturan(ruanganId: _selectedRuanganId);
    kas.fetchPenerimaList();
  }

  String _formatRupiah(num number) {
    final str = number.toInt().toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write('.');
      }
    }
    return 'Rp ${buffer.toString().split('').reversed.join('')}';
  }

  // =========================================================================
  // 1. MODAL PENGATURAN TARGET KAS
  // =========================================================================
  void _openPengaturanSheet() {
    HapticHelper.light();
    final kas = context.read<KasProvider>();
    final selectedId = _selectedRuanganId ?? kas.ringkasan?.ruanganId;
    final pengaturan = kas.pengaturan;
    final nominalLakiCtrl = TextEditingController(
      text: (pengaturan?.nominalLaki ?? 0).toString(),
    );
    final nominalPerempuanCtrl = TextEditingController(
      text: (pengaturan?.nominalPerempuan ?? 0).toString(),
    );
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final theme = Theme.of(context);
          final colorScheme = theme.colorScheme;
          final bottomInset = MediaQuery.of(context).viewInsets.bottom;
          final systemBottom = MediaQuery.of(context).padding.bottom;
          final bottomPadding = bottomInset > 0
              ? (bottomInset + 20)
              : (systemBottom + 24);

          return Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: AppIcon(
                        icon: HugeIcons.strokeRoundedPreferenceHorizontal,
                        color: colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Target Iuran Kas Ruangan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            kas.ringkasan?.namaRuangan ?? 'Kelas Binaan',
                            style: TextStyle(
                              fontSize: 11,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Tentukan target iuran kas per semester/tahun untuk murid putra dan putri di kelas ini.',
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: nominalLakiCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Target Kas Murid Putra (Rp)',
                    prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedMaleSymbol, color: Colors.blue),
                  ),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: nominalPerempuanCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Target Kas Murid Putri (Rp)',
                    prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedFemaleSymbol, color: Colors.pink),
                  ),
                ),
                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final laki =
                              int.tryParse(nominalLakiCtrl.text.trim()) ?? 0;
                          final perempuan =
                              int.tryParse(nominalPerempuanCtrl.text.trim()) ??
                              0;

                          setModalState(() => isSaving = true);
                          HapticHelper.medium();

                          final success = await context
                              .read<KasProvider>()
                              .updatePengaturan(
                                ruanganId: selectedId,
                                nominalLaki: laki,
                                nominalPerempuan: perempuan,
                              );

                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  success
                                      ? 'Pengaturan nominal kas ruangan berhasil diperbarui!'
                                      : 'Gagal memperbarui target kas.',
                                ),
                                backgroundColor: success
                                    ? colorScheme.primary
                                    : colorScheme.error,
                              ),
                            );
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan Pengaturan Target'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // =========================================================================
  // 2. MODAL INPUT BAYAR KAS SANTRI
  // =========================================================================
  void _openBayarSheet(MuridKasItem murid) {
    HapticHelper.light();
    final nominalController = TextEditingController(text: '10000');
    final tanggalController = TextEditingController(
      text: DateHelper.toYmd(DateTime.now()),
    );
    bool isSaving = false;
    final sisa = murid.targetKas > murid.totalDibayar
        ? murid.targetKas - murid.totalDibayar
        : 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final theme = Theme.of(context);
          final colorScheme = theme.colorScheme;
          final bottomInset = MediaQuery.of(context).viewInsets.bottom;
          final systemBottom = MediaQuery.of(context).padding.bottom;
          final bottomPadding = bottomInset > 0
              ? (bottomInset + 20)
              : (systemBottom + 24);

          return Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Catat Iuran Kas Murid',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${murid.nama} (NISM: ${murid.nism})',
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Total Masuk: ${_formatRupiah(murid.totalDibayar)}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '•  Sisa: ${_formatRupiah(sisa)}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: sisa > 0
                              ? AppColors.amberAccent
                              : colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Pilihan Cepat Nominal
                const Text(
                  'Pilihan Cepat Nominal:',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ...[5000, 10000, 20000, 50000].map((nom) {
                      return ActionChip(
                        label: Text(_formatRupiah(nom)),
                        onPressed: () {
                          setModalState(() {
                            nominalController.text = nom.toString();
                          });
                        },
                      );
                    }),
                    if (sisa > 0)
                      ActionChip(
                        backgroundColor: colorScheme.primary.withValues(
                          alpha: 0.15,
                        ),
                        label: Text(
                          'Lunasi Sisa (${_formatRupiah(sisa)})',
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: () {
                          setModalState(() {
                            nominalController.text = sisa.toString();
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: nominalController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Nominal Pembayaran (Rp)',
                    prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedDollarCircle),
                  ),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: tanggalController,
                  decoration: InputDecoration(
                    labelText: 'Tanggal Pembayaran (YYYY-MM-DD)',
                    prefixIcon: const AppIcon(icon: HugeIcons.strokeRoundedCalendar01),
                    suffixIcon: IconButton(
                      icon: const AppIcon(icon: HugeIcons.strokeRoundedCalendarSetting01),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now().subtract(
                            const Duration(days: 90),
                          ),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setModalState(() {
                            tanggalController.text = DateHelper.toYmd(picked);
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final jumlah = num.tryParse(
                            nominalController.text.trim(),
                          );
                          if (jumlah == null || jumlah <= 0) return;

                          setModalState(() => isSaving = true);
                          HapticHelper.medium();

                          final success = await context
                              .read<KasProvider>()
                              .bayarKas(
                                muridId: murid.muridId,
                                jumlahBayar: jumlah,
                                tanggalBayar: tanggalController.text.trim(),
                              );

                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  success
                                      ? 'Pembayaran kas ${murid.nama} sebesar ${_formatRupiah(jumlah)} berhasil dicatat!'
                                      : 'Gagal mencatat kas santri.',
                                ),
                                backgroundColor: success
                                    ? colorScheme.primary
                                    : colorScheme.error,
                              ),
                            );
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan Pembayaran Kas'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // =========================================================================
  // 2.1 MODAL EDIT BAYAR KAS
  // =========================================================================
  void _openEditBayarSheet(MuridKasItem murid, RiwayatBayarKasItem riwayat) {
    HapticHelper.light();
    final nominalController = TextEditingController(
      text: riwayat.jumlahBayar.toInt().toString(),
    );
    final tanggalController = TextEditingController(text: riwayat.tanggalBayar);
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final theme = Theme.of(context);
          final colorScheme = theme.colorScheme;
          final bottomInset = MediaQuery.of(context).viewInsets.bottom;
          final systemBottom = MediaQuery.of(context).padding.bottom;
          final bottomPadding = bottomInset > 0
              ? (bottomInset + 20)
              : (systemBottom + 24);

          return Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: AppIcon(
                        icon: HugeIcons.strokeRoundedNoteEdit,
                        color: colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Edit Pembayaran Kas',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${murid.nama} (NISM: ${murid.nism})',
                            style: TextStyle(
                              fontSize: 11,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Pilihan Cepat Nominal
                const Text(
                  'Pilihan Cepat Nominal:',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [5000, 10000, 20000, 50000].map((nom) {
                    return ActionChip(
                      label: Text(_formatRupiah(nom)),
                      onPressed: () {
                        setModalState(() {
                          nominalController.text = nom.toString();
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: nominalController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Nominal Pembayaran (Rp)',
                    prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedDollarCircle),
                  ),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: tanggalController,
                  decoration: InputDecoration(
                    labelText: 'Tanggal Pembayaran (YYYY-MM-DD)',
                    prefixIcon: const AppIcon(icon: HugeIcons.strokeRoundedCalendar01),
                    suffixIcon: IconButton(
                      icon: const AppIcon(icon: HugeIcons.strokeRoundedCalendarSetting01),
                      onPressed: () async {
                        final initial =
                            DateTime.tryParse(tanggalController.text) ??
                            DateTime.now();
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: initial,
                          firstDate: DateTime.now().subtract(
                            const Duration(days: 120),
                          ),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setModalState(() {
                            tanggalController.text = DateHelper.toYmd(picked);
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final jumlah = num.tryParse(
                            nominalController.text.trim(),
                          );
                          if (jumlah == null || jumlah <= 0) return;

                          setModalState(() => isSaving = true);
                          HapticHelper.medium();

                          final success = await context
                              .read<KasProvider>()
                              .updateBayarKas(
                                id: riwayat.id,
                                muridId: murid.muridId,
                                jumlahBayar: jumlah,
                                tanggalBayar: tanggalController.text.trim(),
                              );

                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  success
                                      ? 'Pembayaran kas ${murid.nama} berhasil diperbarui menjadi ${_formatRupiah(jumlah)}!'
                                      : 'Gagal memperbarui pembayaran kas.',
                                ),
                                backgroundColor: success
                                    ? colorScheme.primary
                                    : colorScheme.error,
                              ),
                            );
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan Perubahan'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // =========================================================================
  // 3. MODAL RIWAYAT CICILAN KAS SANTRI
  // =========================================================================
  void _openRiwayatSheet(MuridKasItem murid) {
    HapticHelper.light();
    context.read<KasProvider>().fetchRiwayatMurid(murid.muridId);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Consumer<KasProvider>(
        builder: (context, provider, _) {
          final theme = Theme.of(context);
          final colorScheme = theme.colorScheme;
          final systemBottom = MediaQuery.of(context).padding.bottom;

          return Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            padding: EdgeInsets.fromLTRB(20, 12, 20, systemBottom + 24),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.75,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Riwayat Iuran Kas',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${murid.nama} (Total Masuk: ${_formatRupiah(murid.totalDibayar)} / Target: ${_formatRupiah(murid.targetKas)})',
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: provider.isLoading
                      ? const ShimmerLoadingList(count: 3)
                      : provider.riwayatSantri.isEmpty
                      ? const Center(
                          child: Text('Belum ada riwayat pembayaran kas.'),
                        )
                      : ListView.builder(
                          itemCount: provider.riwayatSantri.length,
                          itemBuilder: (context, index) {
                            final r = provider.riwayatSantri[index];
                            return GlassCard(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _formatRupiah(r.jumlahBayar),
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          r.hariTanggal ?? r.tanggalBayar,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: r.isDisetor
                                              ? colorScheme.primaryContainer
                                              : AppColors.amberAccent
                                                    .withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          r.isDisetor
                                              ? '✓ Disetor'
                                              : '● Di Wali',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: r.isDisetor
                                                ? colorScheme.onPrimaryContainer
                                                : AppColors.amberAccent,
                                          ),
                                        ),
                                      ),
                                      if (!r.isDisetor) ...[
                                        const SizedBox(width: 4),
                                        IconButton(
                                          icon: AppIcon(
                                            icon: HugeIcons.strokeRoundedPencilEdit01,
                                            size: 18,
                                            color: colorScheme.primary,
                                          ),
                                          tooltip: 'Edit Pembayaran',
                                          onPressed: () {
                                            _openEditBayarSheet(murid, r);
                                          },
                                        ),
                                        IconButton(
                                          icon: const AppIcon(
                                            icon: HugeIcons.strokeRoundedDelete02,
                                            size: 18,
                                            color: AppColors.roseDanger,
                                          ),
                                          tooltip: 'Batalkan Pembayaran',
                                          onPressed: () async {
                                            final confirm = await showDialog<bool>(
                                              context: context,
                                              builder: (c) => AlertDialog(
                                                title: const Text(
                                                  'Batalkan Pembayaran Kas?',
                                                ),
                                                content: Text(
                                                  'Yakin ingin membatalkan pembayaran ${_formatRupiah(r.jumlahBayar)} tanggal ${r.hariTanggal ?? r.tanggalBayar}?',
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(c, false),
                                                    child: const Text('Batal'),
                                                  ),
                                                  ElevatedButton(
                                                    style:
                                                        ElevatedButton.styleFrom(
                                                          backgroundColor:
                                                              AppColors
                                                                  .roseDanger,
                                                        ),
                                                    onPressed: () =>
                                                        Navigator.pop(c, true),
                                                    child: const Text('Hapus'),
                                                  ),
                                                ],
                                              ),
                                            );
                                            if (confirm == true &&
                                                context.mounted) {
                                              await context
                                                  .read<KasProvider>()
                                                  .hapusBayarKas(
                                                    id: r.id,
                                                    muridId: murid.muridId,
                                                  );
                                            }
                                          },
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // =========================================================================
  // 4. MODAL SETOR KAS KE TABUNGAN MADRASAH
  // =========================================================================
  void _openSetorSheet() {
    HapticHelper.light();
    final kas = context.read<KasProvider>();
    final ringkasan = kas.ringkasan;
    if (ringkasan == null) return;

    final sisaDiWali = ringkasan.sisaDiTanganWali;
    if (sisaDiWali <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak ada uang kas fisik di tangan Wali untuk diajukan setor.',
          ),
          backgroundColor: AppColors.amberAccent,
        ),
      );
      return;
    }

    final nominalController = TextEditingController(
      text: sisaDiWali.toInt().toString(),
    );
    final tanggalController = TextEditingController(
      text: DateHelper.toYmd(DateTime.now()),
    );
    final keteranganController = TextEditingController();
    int? selectedPenerimaId = kas.penerimaList.isNotEmpty
        ? kas.penerimaList.first.id
        : null;
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final theme = Theme.of(context);
          final colorScheme = theme.colorScheme;
          final isDark = theme.brightness == Brightness.dark;
          final bottomInset = MediaQuery.of(context).viewInsets.bottom;
          final systemBottom = MediaQuery.of(context).padding.bottom;
          final bottomPadding = bottomInset > 0
              ? (bottomInset + 20)
              : (systemBottom + 24);

          return Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding),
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
                        color: colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: AppIcon(
                          icon: HugeIcons.strokeRoundedBank,
                          color: colorScheme.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Setor ke Tabungan Madrasah',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Ruangan ${ringkasan.namaRuangan} (${ringkasan.levelNama})',
                              style: TextStyle(
                                fontSize: 11,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Info Tabungan Tujuan & Sisa Fisik
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(
                        alpha: isDark ? 0.12 : 0.08,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colorScheme.primary.withValues(
                          alpha: isDark ? 0.25 : 0.20,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AppIcon(
                              icon: HugeIcons.strokeRoundedInformationCircle,
                              color: colorScheme.primary,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Uang Fisik Kas di Tangan Wali:',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ),
                            Text(
                              _formatRupiah(sisaDiWali),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        if (ringkasan.tabungan != null) ...[
                          const SizedBox(height: 6),
                          const Divider(height: 1),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Tujuan: Rek. ${ringkasan.tabungan!.nomorRekening}',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.black54,
                                ),
                              ),
                              Text(
                                'Saldo: ${_formatRupiah(ringkasan.tabungan!.saldo)}',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Catatan Alur Verifikasi
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.amberAccent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.amberAccent.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppIcon(
                          icon: HugeIcons.strokeRoundedHourglass,
                          size: 16,
                          color: AppColors.amberAccent,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Pengajuan setoran akan berstatus "Menunggu Verifikasi" hingga fisik uang diterima & disetujui Admin/Petugas Tabungan di Web Backend.',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: AppColors.amberAccent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Pilihan Cepat
                  const Text(
                    'Pilihan Cepat Nominal Setor:',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ...[
                        50000,
                        100000,
                        200000,
                      ].where((n) => n <= sisaDiWali).map((nom) {
                        return ActionChip(
                          label: Text(_formatRupiah(nom)),
                          onPressed: () {
                            setModalState(() {
                              nominalController.text = nom.toString();
                            });
                          },
                        );
                      }),
                      ActionChip(
                        backgroundColor: colorScheme.primary.withValues(
                          alpha: 0.15,
                        ),
                        label: Text(
                          'Setor Semua (${_formatRupiah(sisaDiWali)})',
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: () {
                          setModalState(() {
                            nominalController.text = sisaDiWali
                                .toInt()
                                .toString();
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: nominalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah yang Disetorkan (Rp)',
                      prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedMoney02),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: tanggalController,
                    decoration: InputDecoration(
                      labelText: 'Tanggal Setoran (YYYY-MM-DD)',
                      prefixIcon: const AppIcon(icon: HugeIcons.strokeRoundedCalendar01),
                      suffixIcon: IconButton(
                        icon: const AppIcon(icon: HugeIcons.strokeRoundedCalendarSetting01),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now().subtract(
                              const Duration(days: 90),
                            ),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setModalState(() {
                              tanggalController.text = DateHelper.toYmd(picked);
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (kas.penerimaList.isNotEmpty)
                    DropdownButtonFormField<int>(
                      initialValue: selectedPenerimaId,
                      decoration: const InputDecoration(
                        labelText: 'Petugas / Penerima Verifikasi',
                        prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedUser),
                      ),
                      items: kas.penerimaList.map((p) {
                        return DropdownMenuItem<int>(
                          value: p.id,
                          child: Text('${p.name} (${p.role})'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setModalState(() => selectedPenerimaId = val);
                      },
                    ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: keteranganController,
                    decoration: const InputDecoration(
                      labelText: 'Keterangan / Catatan Setoran (Opsional)',
                      hintText: 'Misal: Setoran Kas Bulan September',
                      prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedNote01),
                    ),
                  ),
                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: isSaving
                        ? null
                        : () async {
                            final jumlah = num.tryParse(
                              nominalController.text.trim(),
                            );
                            if (jumlah == null || jumlah <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Nominal setoran tidak valid.'),
                                  backgroundColor: AppColors.roseDanger,
                                ),
                              );
                              return;
                            }
                            if (jumlah > sisaDiWali) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Nominal setoran melebihi sisa uang di tangan wali (${_formatRupiah(sisaDiWali)}).',
                                  ),
                                  backgroundColor: AppColors.roseDanger,
                                ),
                              );
                              return;
                            }

                            setModalState(() => isSaving = true);
                            HapticHelper.medium();

                            final success = await context
                                .read<KasProvider>()
                                .simpanSetoran(
                                  ruanganId: ringkasan.ruanganId,
                                  jumlahSetor: jumlah,
                                  tanggalSetor: tanggalController.text.trim(),
                                  penerimaId: selectedPenerimaId,
                                  keterangan: keteranganController.text.trim(),
                                );

                            if (ctx.mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    success
                                        ? 'Alhamdulillah, pengajuan setoran kas ${_formatRupiah(jumlah)} berhasil diajukan! Menunggu verifikasi petugas.'
                                        : 'Gagal mengajukan setoran kas.',
                                  ),
                                  backgroundColor: success
                                      ? colorScheme.primary
                                      : colorScheme.error,
                                ),
                              );
                            }
                          },
                    child: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Ajukan Setoran ke Tabungan'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // =========================================================================
  // 5. MODAL EDIT SETORAN KE TABUNGAN
  // =========================================================================
  void _openEditSetoranSheet(SetoranKasItem setoran) {
    HapticHelper.light();
    final nominalController = TextEditingController(
      text: setoran.jumlahSetor.toInt().toString(),
    );
    final tanggalController = TextEditingController(text: setoran.tanggalSetor);
    final keteranganController = TextEditingController(
      text: setoran.keterangan != '-' ? setoran.keterangan : '',
    );
    int? selectedPenerimaId = setoran.penerimaId;
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final theme = Theme.of(context);
          final colorScheme = theme.colorScheme;
          final kas = context.watch<KasProvider>();
          final bottomInset = MediaQuery.of(context).viewInsets.bottom;
          final systemBottom = MediaQuery.of(context).padding.bottom;
          final bottomPadding = bottomInset > 0
              ? (bottomInset + 20)
              : (systemBottom + 24);

          return Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding),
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
                        color: colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: AppIcon(
                          icon: HugeIcons.strokeRoundedNoteEdit,
                          color: colorScheme.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Edit Pengajuan Setoran Kas',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: nominalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah yang Disetorkan (Rp)',
                      prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedMoney02),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: tanggalController,
                    decoration: InputDecoration(
                      labelText: 'Tanggal Setoran (YYYY-MM-DD)',
                      prefixIcon: const AppIcon(icon: HugeIcons.strokeRoundedCalendar01),
                      suffixIcon: IconButton(
                        icon: const AppIcon(icon: HugeIcons.strokeRoundedCalendarSetting01),
                        onPressed: () async {
                          final initial =
                              DateTime.tryParse(tanggalController.text) ??
                              DateTime.now();
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: initial,
                            firstDate: DateTime.now().subtract(
                              const Duration(days: 120),
                            ),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setModalState(() {
                              tanggalController.text = DateHelper.toYmd(picked);
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (kas.penerimaList.isNotEmpty)
                    DropdownButtonFormField<int>(
                      initialValue:
                          selectedPenerimaId ?? kas.penerimaList.first.id,
                      decoration: const InputDecoration(
                        labelText: 'Petugas / Penerima Verifikasi',
                        prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedUser),
                      ),
                      items: kas.penerimaList.map((p) {
                        return DropdownMenuItem<int>(
                          value: p.id,
                          child: Text('${p.name} (${p.role})'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setModalState(() => selectedPenerimaId = val);
                      },
                    ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: keteranganController,
                    decoration: const InputDecoration(
                      labelText: 'Keterangan / Catatan Setoran (Opsional)',
                      prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedNote01),
                    ),
                  ),
                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: isSaving
                        ? null
                        : () async {
                            final jumlah = num.tryParse(
                              nominalController.text.trim(),
                            );
                            if (jumlah == null || jumlah <= 0) return;

                            setModalState(() => isSaving = true);
                            HapticHelper.medium();

                            final success = await context
                                .read<KasProvider>()
                                .updateSetoran(
                                  id: setoran.id,
                                  ruanganId: setoran.ruanganId,
                                  jumlahSetor: jumlah,
                                  tanggalSetor: tanggalController.text.trim(),
                                  penerimaId: selectedPenerimaId,
                                  keterangan: keteranganController.text.trim(),
                                );

                            if (ctx.mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    success
                                        ? 'Pengajuan setoran kas berhasil diperbarui menjadi ${_formatRupiah(jumlah)}!'
                                        : 'Gagal memperbarui setoran kas.',
                                  ),
                                  backgroundColor: success
                                      ? colorScheme.primary
                                      : colorScheme.error,
                                ),
                              );
                            }
                          },
                    child: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Simpan Perubahan Pengajuan'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // =========================================================================
  // 6. MODAL CATAT / EDIT PENGELUARAN KAS RUANGAN
  // =========================================================================
  void _openFormPengeluaranSheet({PengeluaranKasItem? item}) {
    HapticHelper.light();
    final kas = context.read<KasProvider>();
    final ringkasan = kas.ringkasan;
    if (ringkasan == null) return;

    final isEdit = item != null;
    final sisaDiWali = ringkasan.sisaDiTanganWali;
    final maxTersedia = isEdit ? (sisaDiWali + item.nominal) : sisaDiWali;

    final judulController = TextEditingController(text: item?.judul ?? '');
    final nominalController = TextEditingController(
      text: item != null ? item.nominal.toInt().toString() : '',
    );
    final tanggalController = TextEditingController(
      text: item?.tanggalPengeluaran ?? DateHelper.toYmd(DateTime.now()),
    );
    final keteranganController = TextEditingController(
      text: (item?.keterangan != null && item!.keterangan != '-')
          ? item.keterangan
          : '',
    );
    String selectedKategori = item?.kategori ?? 'Alat Kebersihan';
    File? pickedNotaFile;
    final picker = ImagePicker();
    bool isSaving = false;

    const kategoriList = [
      'Alat Kebersihan',
      'ATK & Perlengkapan',
      'Kegiatan Kelas',
      'Konsumsi',
      'Sosial / Menjenguk',
      'Lain-lain',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final theme = Theme.of(context);
          final colorScheme = theme.colorScheme;
          final isDark = theme.brightness == Brightness.dark;
          final bottomInset = MediaQuery.of(context).viewInsets.bottom;
          final systemBottom = MediaQuery.of(context).padding.bottom;
          final bottomPadding = bottomInset > 0
              ? (bottomInset + 20)
              : (systemBottom + 24);

          Future<void> pickImage(ImageSource source) async {
            try {
              final XFile? file = await picker.pickImage(
                source: source,
                maxWidth: 1600,
                maxHeight: 1600,
                imageQuality: 85,
              );
              if (file != null) {
                setModalState(() {
                  pickedNotaFile = File(file.path);
                });
              }
            } catch (e) {
              if (ctx.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gagal mengambil foto nota: $e')),
                );
              }
            }
          }

          void showImageSourceModal() {
            HapticHelper.light();
            showModalBottomSheet(
              context: context,
              backgroundColor: colorScheme.surfaceContainerLow,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              builder: (sourceCtx) => SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Pilih Sumber Foto Nota / Kwitansi',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        leading: const AppIcon(icon: HugeIcons.strokeRoundedCamera01),
                        title: const Text('Kamera Langsung'),
                        onTap: () {
                          Navigator.pop(sourceCtx);
                          pickImage(ImageSource.camera);
                        },
                      ),
                      ListTile(
                        leading: const AppIcon(icon: HugeIcons.strokeRoundedAlbum02),
                        title: const Text('Galeri HP'),
                        onTap: () {
                          Navigator.pop(sourceCtx);
                          pickImage(ImageSource.gallery);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding),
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
                        color: colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.roseDanger.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const AppIcon(
                          icon: HugeIcons.strokeRoundedInvoice01,
                          color: AppColors.roseDanger,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEdit
                                  ? 'Edit Pengeluaran Kas'
                                  : 'Catat Pengeluaran Kas',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Ruangan ${ringkasan.namaRuangan} (${ringkasan.levelNama})',
                              style: TextStyle(
                                fontSize: 11,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Info Sisa Kas di Tangan
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.roseDanger.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.roseDanger.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const AppIcon(
                              icon: HugeIcons.strokeRoundedWallet01,
                              color: AppColors.roseDanger,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Saldo Fisik di Tangan Wali:',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.roseDanger,
                                ),
                              ),
                            ),
                            Text(
                              _formatRupiah(maxTersedia),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: AppColors.roseDanger,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Pengeluaran kas ruangan langsung mengurangi saldo fisik yang Anda pegang.',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: AppColors.roseDanger,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Dropdown Kategori
                  DropdownButtonFormField<String>(
                    initialValue: selectedKategori,
                    decoration: const InputDecoration(
                      labelText: 'Kategori Pengeluaran',
                      prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedDashboardSquare01),
                    ),
                    items: kategoriList.map((k) {
                      return DropdownMenuItem<String>(value: k, child: Text(k));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => selectedKategori = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  // Judul Pengeluaran
                  TextField(
                    controller: judulController,
                    decoration: const InputDecoration(
                      labelText: 'Judul / Keperluan Pengeluaran',
                      hintText:
                          'Cth: Beli Sapu & Pel Kelas / Spidol Whiteboard',
                      prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedNoteEdit),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Nominal Pengeluaran
                  TextField(
                    controller: nominalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nominal Pengeluaran (Rp)',
                      prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedMoney02),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Pilihan Cepat Nominal
                  if (maxTersedia > 0) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        ...[
                          5000,
                          10000,
                          20000,
                          50000,
                        ].where((n) => n <= maxTersedia).map((nom) {
                          return ActionChip(
                            label: Text(_formatRupiah(nom)),
                            onPressed: () {
                              setModalState(() {
                                nominalController.text = nom.toString();
                              });
                            },
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Tanggal Pengeluaran
                  TextField(
                    controller: tanggalController,
                    decoration: InputDecoration(
                      labelText: 'Tanggal Pengeluaran (YYYY-MM-DD)',
                      prefixIcon: const AppIcon(icon: HugeIcons.strokeRoundedCalendar01),
                      suffixIcon: IconButton(
                        icon: const AppIcon(icon: HugeIcons.strokeRoundedCalendarSetting01),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now().subtract(
                              const Duration(days: 90),
                            ),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setModalState(() {
                              tanggalController.text = DateHelper.toYmd(picked);
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Keterangan Pengeluaran
                  TextField(
                    controller: keteranganController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Keterangan Tambahan (Opsional)',
                      hintText: 'Rincian toko, rincian barang, dsb.',
                      prefixIcon: AppIcon(icon: HugeIcons.strokeRoundedNote01),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Lampiran Bukti Nota / Kwitansi
                  Text(
                    'Foto Bukti Nota / Kwitansi (Opsional)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),

                  if (pickedNotaFile != null)
                    Stack(
                      children: [
                        Container(
                          height: 160,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: colorScheme.outlineVariant,
                            ),
                            image: DecorationImage(
                              image: FileImage(pickedNotaFile!),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: InkWell(
                            onTap: () {
                              setModalState(() => pickedNotaFile = null);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const AppIcon(
                                icon: HugeIcons.strokeRoundedCancel01,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  else if (isEdit && item.buktiNotaUrl != null)
                    Stack(
                      children: [
                        Container(
                          height: 160,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: colorScheme.outlineVariant,
                            ),
                            image: DecorationImage(
                              image: ResizeImage(
                                NetworkImage(item.buktiNotaUrl!),
                                width: 600,
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: ElevatedButton.icon(
                            onPressed: showImageSourceModal,
                            icon: const AppIcon(icon: HugeIcons.strokeRoundedPencilEdit01, size: 16),
                            label: const Text(
                              'Ganti Nota',
                              style: TextStyle(fontSize: 11),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black54,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    InkWell(
                      onTap: showImageSourceModal,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        height: 90,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isDark
                              ? colorScheme.surfaceContainerHigh
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: colorScheme.outlineVariant),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AppIcon(
                              icon: HugeIcons.strokeRoundedCameraAdd01,
                              size: 24,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Ketuk untuk melampirkan foto nota / struk',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white60 : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),

                  // Tombol Simpan
                  ElevatedButton(
                    onPressed: isSaving
                        ? null
                        : () async {
                            final judul = judulController.text.trim();
                            if (judul.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Judul / keperluan pengeluaran wajib diisi.',
                                  ),
                                  backgroundColor: AppColors.roseDanger,
                                ),
                              );
                              return;
                            }

                            final nominal = num.tryParse(
                              nominalController.text.trim(),
                            );
                            if (nominal == null || nominal <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Nominal pengeluaran tidak valid.',
                                  ),
                                  backgroundColor: AppColors.roseDanger,
                                ),
                              );
                              return;
                            }

                            if (nominal > maxTersedia) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Nominal melebihi sisa kas di tangan wali (${_formatRupiah(maxTersedia)}).',
                                  ),
                                  backgroundColor: AppColors.roseDanger,
                                ),
                              );
                              return;
                            }

                            setModalState(() => isSaving = true);
                            HapticHelper.medium();

                            bool success = false;
                            if (isEdit) {
                              success = await context
                                  .read<KasProvider>()
                                  .updatePengeluaran(
                                    id: item.id,
                                    ruanganId: ringkasan.ruanganId,
                                    judul: judul,
                                    nominal: nominal,
                                    tanggalPengeluaran: tanggalController.text
                                        .trim(),
                                    kategori: selectedKategori,
                                    keterangan: keteranganController.text
                                        .trim(),
                                    buktiNotaPath: pickedNotaFile?.path,
                                  );
                            } else {
                              success = await context
                                  .read<KasProvider>()
                                  .simpanPengeluaran(
                                    ruanganId: ringkasan.ruanganId,
                                    judul: judul,
                                    nominal: nominal,
                                    tanggalPengeluaran: tanggalController.text
                                        .trim(),
                                    kategori: selectedKategori,
                                    keterangan: keteranganController.text
                                        .trim(),
                                    buktiNotaPath: pickedNotaFile?.path,
                                  );
                            }

                            if (ctx.mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    success
                                        ? (isEdit
                                              ? 'Pengeluaran kas berhasil diperbarui.'
                                              : 'Alhamdulillah, pengeluaran kas ${_formatRupiah(nominal)} berhasil dicatat.')
                                        : 'Gagal menyimpan pengeluaran kas.',
                                  ),
                                  backgroundColor: success
                                      ? colorScheme.primary
                                      : AppColors.roseDanger,
                                ),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.roseDanger,
                      foregroundColor: Colors.white,
                    ),
                    child: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            isEdit
                                ? 'Simpan Perubahan Pengeluaran'
                                : 'Catat Pengeluaran Kas',
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // =========================================================================
  // 7. DIALOG KONFIRMASI HAPUS PENGELUARAN
  // =========================================================================
  void _confirmHapusPengeluaran(PengeluaranKasItem item) {
    HapticHelper.warning();
    final kas = context.read<KasProvider>();
    final ringkasan = kas.ringkasan;
    if (ringkasan == null) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            AppIcon(icon: HugeIcons.strokeRoundedDelete02, color: AppColors.roseDanger),
            SizedBox(width: 8),
            Text('Hapus Pengeluaran?'),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus catatan pengeluaran "${item.judul}" senilai ${_formatRupiah(item.nominal)}?\n\nSaldo kas di tangan Wali Ruangan akan dikembalikan secara otomatis.',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.roseDanger,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await kas.hapusPengeluaran(
                id: item.id,
                ruanganId: ringkasan.ruanganId,
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Pengeluaran kas berhasil dihapus. Saldo kas dikembalikan.'
                          : 'Gagal menghapus pengeluaran kas.',
                    ),
                    backgroundColor: success
                        ? Theme.of(context).colorScheme.primary
                        : AppColors.roseDanger,
                  ),
                );
              }
            },
            child: const Text('Hapus Pengeluaran'),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 8. DIALOG LIHAT BUKTI NOTA
  // =========================================================================
  void _showBuktiNotaDialog(PengeluaranKasItem item) {
    HapticHelper.light();
    if (item.buktiNotaUrl == null) return;

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.judul,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${item.kategori} • ${_formatRupiah(item.nominal)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.roseDanger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const AppIcon(icon: HugeIcons.strokeRoundedCancel01),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Container(
              constraints: const BoxConstraints(maxHeight: 400),
              color: Colors.black12,
              child: InteractiveViewer(
                panEnabled: true,
                boundaryMargin: const EdgeInsets.all(20),
                minScale: 0.5,
                maxScale: 3.5,
                child: Image.network(
                  item.buktiNotaUrl!,
                  fit: BoxFit.contain,
                  cacheWidth: 1080,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: Text('Gagal memuat gambar bukti nota.'),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Tanggal: ${item.hariTanggal ?? item.tanggalPengeluaran} | Oleh: ${item.pencatatNama}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<List<dynamic>> _getKategoriIcon(String kategori) {
    switch (kategori) {
      case 'Alat Kebersihan':
        return HugeIcons.strokeRoundedClean;
      case 'ATK & Perlengkapan':
        return HugeIcons.strokeRoundedNoteEdit;
      case 'Kegiatan Kelas':
        return HugeIcons.strokeRoundedUserGroup;
      case 'Konsumsi':
        return HugeIcons.strokeRoundedRestaurant01;
      case 'Sosial / Menjenguk':
        return HugeIcons.strokeRoundedHandHeart;
      default:
        return HugeIcons.strokeRoundedInvoice01;
    }
  }

  Color _getKategoriColor(String kategori) {
    switch (kategori) {
      case 'Alat Kebersihan':
        return const Color(0xFF0284C7);
      case 'ATK & Perlengkapan':
        return const Color(0xFF6366F1);
      case 'Kegiatan Kelas':
        return const Color(0xFF8B5CF6);
      case 'Konsumsi':
        return const Color(0xFFF59E0B);
      case 'Sosial / Menjenguk':
        return const Color(0xFFEC4899);
      default:
        return const Color(0xFF10B981);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final kas = context.watch<KasProvider>();
    final roomList = kas.ringkasan?.ruanganList ?? [];

    return Scaffold(
      appBar: CustomAppBar(
        titleText: 'Kas Ruangan',
        subtitleText: kas.ringkasan?.namaRuangan ?? 'Kelas Binaan',
        actions: [
          CircularIconButton(
            icon: HugeIcons.strokeRoundedPreferenceHorizontal,
            tooltip: 'Pengaturan Target Kas',
            iconColor: colorScheme.primary,
            onPressed: _openPengaturanSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          // 0. Pemilih Ruangan (Jika Wali memiliki >1 Ruangan)
          if (roomList.length > 1) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const AppIcon(icon: HugeIcons.strokeRoundedDoor01, size: 18),
                    const SizedBox(width: 8),
                    const Text(
                      'Pilih Kelas: ',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _selectedRuanganId ?? kas.ringkasan?.ruanganId,
                          isDense: true,
                          items: roomList.map((r) {
                            return DropdownMenuItem<int>(
                              value: r.id,
                              child: Text('${r.namaRuangan} (${r.levelNama})'),
                            );
                          }).toList(),
                          onChanged: (newId) {
                            if (newId != null) {
                              setState(() => _selectedRuanganId = newId);
                              context.read<KasProvider>().fetchRingkasan(
                                ruanganId: newId,
                              );
                              context.read<KasProvider>().fetchRiwayatSetoran(
                                ruanganId: newId,
                              );
                              context
                                  .read<KasProvider>()
                                  .fetchRiwayatPengeluaran(ruanganId: newId);
                              context.read<KasProvider>().fetchPengaturan(
                                ruanganId: newId,
                              );
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          // 1. Navigation Segmented Tab Bar (Bayar vs Pengeluaran vs Setor)
          SegmentedTabBar(
            selectedIndex: _tabController.index,
            onTabChanged: (idx) {
              _tabController.animateTo(idx);
              setState(() {});
            },
            items: [
              SegmentedTabItem(
                activeIcon: HugeIcons.strokeRoundedMoney02,
                inactiveIcon: HugeIcons.strokeRoundedMoney02,
                label: 'Bayar Kas',
                activeColor: colorScheme.primary,
              ),
              SegmentedTabItem(
                activeIcon: HugeIcons.strokeRoundedInvoice01,
                inactiveIcon: HugeIcons.strokeRoundedInvoice01,
                label: 'Pengeluaran',
                activeColor: colorScheme.primary,
              ),
              SegmentedTabItem(
                activeIcon: HugeIcons.strokeRoundedBank,
                inactiveIcon: HugeIcons.strokeRoundedBank,
                label: 'Setor ke Tabungan',
                activeColor: colorScheme.primary,
              ),
            ],
          ),

          // 2. Tab Bar Views
          Expanded(
            child: ResponsiveCenter(
              maxWidth: 1120,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildBayarTabView(isDark, kas),
                  _buildPengeluaranTabView(isDark, kas),
                  _buildSetorTabView(isDark, kas),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB VIEW 1: BAYAR KAS SANTRI
  // =========================================================================
  Widget _buildBayarTabView(bool isDark, KasProvider kas) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final filteredList = kas.muridList.where((m) {
      final matchQuery =
          m.nama.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          m.nism.contains(_searchQuery);
      if (_filterStatus == 'Lunas') {
        return matchQuery && m.status == 'Lunas';
      } else if (_filterStatus == 'Belum Lunas') {
        return matchQuery && m.status != 'Lunas';
      }
      return matchQuery;
    }).toList();

    return RefreshIndicator(
      onRefresh: () async => _loadData(),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          6,
          16,
          40 + MediaQuery.of(context).padding.bottom,
        ),
        children: [
          // Ringkasan Finansial Card
          if (kas.ringkasan != null)
            GlassCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: AppIcon(
                              icon: HugeIcons.strokeRoundedWallet01,
                              color: colorScheme.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Kas ${kas.ringkasan!.namaRuangan}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                kas.ringkasan!.levelNama,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${kas.ringkasan!.totalMurid} Murid',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Target Kas Ruangan Progress Section
                  const SizedBox(height: 14),
                  Builder(
                    builder: (context) {
                      final targetKas = kas.ringkasan!.totalTargetKas;
                      final terkumpul = kas.ringkasan!.totalTerkumpul;
                      final progress = targetKas > 0
                          ? (terkumpul / targetKas).clamp(0.0, 1.0)
                          : 0.0;
                      final persen = targetKas > 0
                          ? (terkumpul / targetKas * 100)
                          : 0.0;
                      final isLengkap = targetKas > 0 && terkumpul >= targetKas;
                      final sisaTarget = targetKas > terkumpul
                          ? (targetKas - terkumpul)
                          : 0;

                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _openPengaturanSheet,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isLengkap
                                  ? (isDark
                                        ? AppColors.hadirBgDark
                                        : AppColors.hadirBgLight)
                                  : colorScheme.primary.withValues(
                                      alpha: isDark ? 0.12 : 0.08,
                                    ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isLengkap
                                    ? (isDark
                                          ? AppColors.hadirBorderDark
                                          : AppColors.hadirBorderLight)
                                    : colorScheme.primary.withValues(
                                        alpha: isDark ? 0.25 : 0.20,
                                      ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        AppIcon(
                                          icon: HugeIcons.strokeRoundedFlag02,
                                          size: 16,
                                          color: colorScheme.primary,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Target Kas Ruangan',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: isDark
                                                ? Colors.white.withValues(
                                                    alpha: 0.85,
                                                  )
                                                : Colors.black87,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Text(
                                          targetKas > 0
                                              ? _formatRupiah(targetKas)
                                              : 'Belum Diatur',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w900,
                                            color: targetKas > 0
                                                ? colorScheme.primary
                                                : AppColors.amberAccent,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        AppIcon(
                                          icon: HugeIcons.strokeRoundedPreferenceHorizontal,
                                          size: 13,
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(5),
                                  child: LinearProgressIndicator(
                                    value: progress.toDouble(),
                                    minHeight: 6,
                                    backgroundColor: colorScheme.primary
                                        .withValues(alpha: 0.15),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      colorScheme.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      targetKas > 0
                                          ? '${persen.toStringAsFixed(1)}% terkumpul'
                                          : 'Ketuk untuk atur target',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                    Text(
                                      targetKas > 0
                                          ? (isLengkap
                                                ? 'Target Terpenuhi ✓'
                                                : 'Kekurangan: ${_formatRupiah(sisaTarget)}')
                                          : 'Atur nominal per murid',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: isLengkap
                                            ? FontWeight.bold
                                            : FontWeight.w500,
                                        color: isLengkap
                                            ? colorScheme.primary
                                            : colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  // Tabungan Kas Ruangan Account Chip
                  if (kas.ringkasan?.tabungan != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(
                          alpha: isDark ? 0.12 : 0.08,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: colorScheme.primary.withValues(
                            alpha: isDark ? 0.25 : 0.20,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          AppIcon(
                            icon: HugeIcons.strokeRoundedBank,
                            size: 16,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Rek. Tabungan: ${kas.ringkasan!.tabungan!.nomorRekening} (Saldo: ${_formatRupiah(kas.ringkasan!.tabungan!.saldo)})',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(
                                alpha: 0.15,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              kas.ringkasan!.tabungan!.status,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildSummaryItem(
                        'Terkumpul',
                        _formatRupiah(kas.ringkasan!.totalTerkumpul),
                        colorScheme.primary,
                        isDark,
                      ),
                      Container(
                        height: 36,
                        width: 1,
                        color: colorScheme.outlineVariant,
                      ),
                      _buildSummaryItem(
                        'Pengeluaran',
                        _formatRupiah(kas.ringkasan!.totalPengeluaran),
                        AppColors.roseDanger,
                        isDark,
                        onTap: () {
                          _tabController.animateTo(1);
                        },
                      ),
                      Container(
                        height: 36,
                        width: 1,
                        color: colorScheme.outlineVariant,
                      ),
                      _buildSummaryItem(
                        'Di Tabungan',
                        _formatRupiah(kas.ringkasan!.totalSudahDisetor),
                        AppColors.skyBlueAccent,
                        isDark,
                        onTap: () {
                          _tabController.animateTo(2);
                        },
                      ),
                      Container(
                        height: 36,
                        width: 1,
                        color: colorScheme.outlineVariant,
                      ),
                      _buildSummaryItem(
                        'Di Tangan Wali',
                        _formatRupiah(kas.ringkasan!.sisaDiTanganWali),
                        kas.ringkasan!.sisaDiTanganWali > 0
                            ? AppColors.amberAccent
                            : Colors.grey,
                        isDark,
                        onTap: _openSetorSheet,
                      ),
                    ],
                  ),
                  if (kas.ringkasan!.totalMenungguVerifikasi > 0) ...[
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => _tabController.animateTo(2),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.amberAccent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.amberAccent.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const AppIcon(
                              icon: HugeIcons.strokeRoundedHourglass,
                              size: 14,
                              color: AppColors.amberAccent,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Menunggu Verifikasi Setoran: ${_formatRupiah(kas.ringkasan!.totalMenungguVerifikasi)}',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.amberAccent,
                                ),
                              ),
                            ),
                            const Text(
                              'Lihat >',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.amberAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 16),

          // Search & Filter Bar
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Cari murid...',
                    prefixIcon: const AppIcon(icon: HugeIcons.strokeRoundedSearch01, size: 20),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    isDense: true,
                  ),
                  onChanged: (val) {
                    setState(() => _searchQuery = val);
                  },
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _filterStatus,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: 'Semua', child: Text('Semua')),
                  DropdownMenuItem(value: 'Lunas', child: Text('Lunas')),
                  DropdownMenuItem(
                    value: 'Belum Lunas',
                    child: Text('Belum Lunas'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _filterStatus = val);
                },
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Murid List
          if (kas.isLoading)
            const ShimmerLoadingList(count: 4, height: 86)
          else if (filteredList.isEmpty)
            const GlassCard(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('Tidak ada murid ditemukan.')),
            )
          else
            ...filteredList.map((m) {
              final isLunas = m.status == 'Lunas';
              final progress = m.targetKas > 0
                  ? (m.totalDibayar / m.targetKas).clamp(0.0, 1.0)
                  : 1.0;
              final isPutra = m.jenisKelamin == 'L';

              return GlassCard(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              AppAvatar(
                                radius: 18,
                                name: m.nama,
                                imageUrl: m.foto,
                                fit: BoxFit.cover,
                                alignment: Alignment.topCenter,
                                backgroundColor: isPutra
                                    ? Colors.blue.withValues(alpha: 0.15)
                                    : Colors.pink.withValues(alpha: 0.15),
                                textColor: isPutra ? Colors.blue : Colors.pink,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.nama,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      'NISM: ${m.nism} • ${isPutra ? "Putra" : "Putri"}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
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
                            color: isLunas
                                ? colorScheme.primaryContainer
                                : AppColors.amberAccent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            m.status,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isLunas
                                  ? colorScheme.onPrimaryContainer
                                  : AppColors.amberAccent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation(
                          isLunas ? colorScheme.primary : AppColors.amberAccent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Masuk: ${_formatRupiah(m.totalDibayar)} / ${_formatRupiah(m.targetKas)}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (!isLunas && m.sisaTunggakan > 0)
                              Text(
                                'Sisa: ${_formatRupiah(m.sisaTunggakan)}',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.amberAccent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                        Row(
                          children: [
                            TextButton(
                              onPressed: () => _openRiwayatSheet(m),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Riwayat',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                            const SizedBox(width: 6),
                            ElevatedButton(
                              onPressed: () => _openBayarSheet(m),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                '+ Bayar',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB VIEW 2: PENGELUARAN KAS RUANGAN
  // =========================================================================
  Widget _buildPengeluaranTabView(bool isDark, KasProvider kas) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final riwayat = kas.riwayatPengeluaran;
    final ringkasan = kas.ringkasan;
    final sisaDiWali = ringkasan?.sisaDiTanganWali ?? 0;
    final rawList = riwayat?.list ?? [];

    final filteredList = rawList.where((item) {
      final matchKategori =
          _filterKategoriPengeluaran == 'Semua' ||
          item.kategori == _filterKategoriPengeluaran;
      final query = _searchPengeluaranQuery.toLowerCase();
      final matchQuery =
          query.isEmpty ||
          item.judul.toLowerCase().contains(query) ||
          item.keterangan.toLowerCase().contains(query) ||
          item.pencatatNama.toLowerCase().contains(query);
      return matchKategori && matchQuery;
    }).toList();

    return RefreshIndicator(
      onRefresh: () async => _loadData(),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          6,
          16,
          40 + MediaQuery.of(context).padding.bottom,
        ),
        children: [
          // Pengeluaran Summary Card
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.roseDanger.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const AppIcon(
                            icon: HugeIcons.strokeRoundedInvoice01,
                            color: AppColors.roseDanger,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Buku Pengeluaran Kas',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              ringkasan?.namaRuangan ?? 'Kelas Binaan',
                              style: TextStyle(
                                fontSize: 11,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.roseDanger.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${rawList.length} Transaksi',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.roseDanger,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildSummaryItem(
                      'Total Keluar',
                      _formatRupiah(
                        riwayat?.totalPengeluaran ??
                            ringkasan?.totalPengeluaran ??
                            0,
                      ),
                      AppColors.roseDanger,
                      isDark,
                    ),
                    Container(
                      height: 36,
                      width: 1,
                      color: colorScheme.outlineVariant,
                    ),
                    _buildSummaryItem(
                      'Sisa di Tangan',
                      _formatRupiah(sisaDiWali),
                      AppColors.amberAccent,
                      isDark,
                      onTap: _openSetorSheet,
                    ),
                    Container(
                      height: 36,
                      width: 1,
                      color: colorScheme.outlineVariant,
                    ),
                    _buildSummaryItem(
                      'Kas Terkumpul',
                      _formatRupiah(ringkasan?.totalTerkumpul ?? 0),
                      colorScheme.primary,
                      isDark,
                      onTap: () => _tabController.animateTo(0),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Tombol Catat Pengeluaran Baru
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _openFormPengeluaranSheet(),
                    icon: const AppIcon(icon: HugeIcons.strokeRoundedShoppingCartAdd01, size: 18),
                    label: const Text(
                      'Catat Pengeluaran Kas',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.roseDanger,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Search Bar
          TextField(
            decoration: InputDecoration(
              hintText: 'Cari keperluan pengeluaran...',
              prefixIcon: const AppIcon(icon: HugeIcons.strokeRoundedSearch01, size: 20),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 8,
                horizontal: 12,
              ),
              isDense: true,
            ),
            onChanged: (val) {
              setState(() => _searchPengeluaranQuery = val);
            },
          ),
          const SizedBox(height: 10),

          // Filter Kategori Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children:
                  [
                    'Semua',
                    'Alat Kebersihan',
                    'ATK & Perlengkapan',
                    'Kegiatan Kelas',
                    'Konsumsi',
                    'Sosial / Menjenguk',
                    'Lain-lain',
                  ].map((kategori) {
                    final isSelected = _filterKategoriPengeluaran == kategori;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        label: Text(kategori),
                        selected: isSelected,
                        onSelected: (selected) {
                          HapticHelper.selection();
                          setState(() => _filterKategoriPengeluaran = kategori);
                        },
                        selectedColor: AppColors.roseDanger.withValues(
                          alpha: 0.15,
                        ),
                        checkmarkColor: AppColors.roseDanger,
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected
                              ? AppColors.roseDanger
                              : (isDark ? Colors.white70 : Colors.black87),
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // List Pengeluaran
          if (kas.isLoading)
            const ShimmerLoadingList(count: 3, height: 90)
          else if (filteredList.isEmpty)
            GlassCard(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    AppIcon(
                      icon: HugeIcons.strokeRoundedInvoice01,
                      size: 48,
                      color: isDark ? Colors.white24 : Colors.black26,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Belum ada catatan pengeluaran kas.',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pengeluaran kas ruangan dapat dicatat untuk perlengkapan kelas atau operasional harian.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...filteredList.map((item) {
              final catColor = _getKategoriColor(item.kategori);
              final catIcon = _getKategoriIcon(item.kategori);

              return GlassCard(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Kategori & Tanggal
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: catColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppIcon(icon: catIcon, size: 12, color: catColor),
                              const SizedBox(width: 4),
                              Text(
                                item.kategori,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: catColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          item.hariTanggal ?? item.tanggalPengeluaran,
                          style: TextStyle(
                            fontSize: 11,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Judul & Nominal
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.judul,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '- ${_formatRupiah(item.nominal)}',
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                            color: AppColors.roseDanger,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Pencatat
                    Text(
                      'Dicatat oleh: ${item.pencatatNama}',
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),

                    if (item.keterangan.isNotEmpty &&
                        item.keterangan != '-') ...[
                      const SizedBox(height: 4),
                      Text(
                        'Catatan: ${item.keterangan}',
                        style: TextStyle(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],

                    const SizedBox(height: 8),
                    const Divider(height: 1),
                    const SizedBox(height: 4),

                    // Action buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (item.buktiNotaUrl != null)
                          InkWell(
                            onTap: () => _showBuktiNotaDialog(item),
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppIcon(
                                    icon: HugeIcons.strokeRoundedReceiptText,
                                    size: 14,
                                    color: colorScheme.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Lihat Nota',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          const SizedBox.shrink(),
                        Row(
                          children: [
                            IconButton(
                              icon: const AppIcon(icon: HugeIcons.strokeRoundedPencilEdit01, size: 18),
                              tooltip: 'Edit Pengeluaran',
                              onPressed: () =>
                                  _openFormPengeluaranSheet(item: item),
                              visualDensity: VisualDensity.compact,
                            ),
                            IconButton(
                              icon: const AppIcon(
                                icon: HugeIcons.strokeRoundedDelete02,
                                size: 18,
                                color: AppColors.roseDanger,
                              ),
                              tooltip: 'Hapus Pengeluaran',
                              onPressed: () => _confirmHapusPengeluaran(item),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB VIEW 3: SETORAN KE TABUNGAN MADRASAH
  // =========================================================================
  Widget _buildSetorTabView(bool isDark, KasProvider kas) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final riwayat = kas.riwayatSetoran;
    final ringkasan = kas.ringkasan;
    final sisaDiWali = ringkasan?.sisaDiTanganWali ?? 0;
    final tabungan = ringkasan?.tabungan;

    return RefreshIndicator(
      onRefresh: () async => _loadData(),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          6,
          16,
          40 + MediaQuery.of(context).padding.bottom,
        ),
        children: [
          // Setoran Summary Card
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.skyBlueAccent.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const AppIcon(
                            icon: HugeIcons.strokeRoundedBank,
                            color: AppColors.skyBlueAccent,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tabungan Kas Ruangan',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              ringkasan?.namaRuangan ?? 'Kelas Binaan',
                              style: TextStyle(
                                fontSize: 11,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (tabungan != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          tabungan.status,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                  ],
                ),

                // Info Rekening Tabungan Kas Ruangan
                if (tabungan != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [
                                Color.lerp(
                                  colorScheme.primary,
                                  Colors.black,
                                  0.65,
                                )!,
                                Color.lerp(
                                  colorScheme.primary,
                                  Colors.black,
                                  0.85,
                                )!,
                              ]
                            : [
                                colorScheme.primary,
                                Color.lerp(
                                  colorScheme.primary,
                                  Colors.black,
                                  0.25,
                                )!,
                              ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'SALDO TABUNGAN KAS',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatRupiah(tabungan.saldo),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'No. Rekening',
                              style: TextStyle(
                                color: Colors.white60,
                                fontSize: 9.5,
                              ),
                            ),
                            Text(
                              tabungan.nomorRekening,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (tabungan.totalTarik > 0) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.skyBlueAccent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.skyBlueAccent.withValues(
                            alpha: 0.25,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          const AppIcon(
                            icon: HugeIcons.strokeRoundedInformationCircle,
                            size: 14,
                            color: AppColors.skyBlueAccent,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Penarikan kas dari tabungan (${_formatRupiah(tabungan.totalTarik)}) telah dikembalikan ke saldo fisik di tangan Wali.',
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: AppColors.skyBlueAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],

                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildSummaryItem(
                      'Uang di Tangan Wali',
                      _formatRupiah(sisaDiWali),
                      sisaDiWali > 0
                          ? AppColors.roseDanger
                          : colorScheme.primary,
                      isDark,
                    ),
                    Container(
                      height: 36,
                      width: 1,
                      color: colorScheme.outlineVariant,
                    ),
                    _buildSummaryItem(
                      'Menunggu Verif',
                      _formatRupiah(riwayat?.totalMenungguVerifikasi ?? 0),
                      AppColors.amberAccent,
                      isDark,
                    ),
                    Container(
                      height: 36,
                      width: 1,
                      color: colorScheme.outlineVariant,
                    ),
                    _buildSummaryItem(
                      'Masuk Tabungan',
                      _formatRupiah(riwayat?.totalDisetor ?? 0),
                      colorScheme.primary,
                      isDark,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Tombol Setor Baru
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: sisaDiWali > 0 ? _openSetorSheet : null,
                    icon: const AppIcon(icon: HugeIcons.strokeRoundedMoney02, size: 18),
                    label: Text(
                      sisaDiWali > 0
                          ? 'Ajukan Setor ke Tabungan (${_formatRupiah(sisaDiWali)})'
                          : 'Semua Uang Kas Sudah Masuk / Diajukan',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Segmented Switcher untuk Riwayat Setoran vs Penarikan
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark
                  ? colorScheme.surfaceContainerHigh
                  : colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      HapticHelper.selection();
                      setState(() => _riwayatTabType = 0);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _riwayatTabType == 0
                            ? (isDark
                                  ? colorScheme.surfaceContainerHighest
                                  : colorScheme.surface)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        boxShadow: _riwayatTabType == 0
                            ? [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppIcon(
                            icon: HugeIcons.strokeRoundedArrowDown01,
                            size: 15,
                            color: _riwayatTabType == 0
                                ? colorScheme.primary
                                : colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Setoran Kas (${riwayat?.list.length ?? 0})',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: _riwayatTabType == 0
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: _riwayatTabType == 0
                                  ? (isDark
                                        ? Colors.white
                                        : colorScheme.onSurface)
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      HapticHelper.selection();
                      setState(() => _riwayatTabType = 1);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _riwayatTabType == 1
                            ? (isDark
                                  ? colorScheme.surfaceContainerHighest
                                  : colorScheme.surface)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        boxShadow: _riwayatTabType == 1
                            ? [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppIcon(
                            icon: HugeIcons.strokeRoundedArrowUp01,
                            size: 15,
                            color: _riwayatTabType == 1
                                ? AppColors.amberAccent
                                : colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Penarikan Kas (${riwayat?.penarikanList.length ?? 0})',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: _riwayatTabType == 1
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: _riwayatTabType == 1
                                  ? (isDark
                                        ? Colors.white
                                        : colorScheme.onSurface)
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Tampilan Konten sesuai Tab: Setoran (0) vs Penarikan (1)
          if (_riwayatTabType == 0) ...[
            // Daftar Riwayat Setoran
            if (kas.isLoading)
              const ShimmerLoadingList(count: 3, height: 90)
            else if (riwayat == null || riwayat.list.isEmpty)
              const GlassCard(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text('Belum ada riwayat setoran ke tabungan.'),
                ),
              )
            else
              ...riwayat.list.map((s) {
                final isDiterima = s.isDiterima;
                final isMenunggu = s.isMenungguVerifikasi;
                final isDitolak = s.isDitolak;

                return GlassCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatRupiah(s.jumlahSetor),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: isDiterima
                                  ? colorScheme.primary
                                  : (isMenunggu
                                        ? AppColors.amberAccent
                                        : AppColors.roseDanger),
                            ),
                          ),
                          // Status Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isDiterima
                                  ? colorScheme.primaryContainer
                                  : (isMenunggu
                                        ? AppColors.amberAccent.withValues(
                                            alpha: 0.12,
                                          )
                                        : AppColors.roseDanger.withValues(
                                            alpha: 0.12,
                                          )),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              isDiterima
                                  ? '✓ Masuk Tabungan'
                                  : (isMenunggu
                                        ? '⏳ Menunggu Verifikasi'
                                        : '✕ Ditolak'),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isDiterima
                                    ? colorScheme.onPrimaryContainer
                                    : (isMenunggu
                                          ? AppColors.amberAccent
                                          : AppColors.roseDanger),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tanggal Pengajuan: ${s.hariTanggal ?? s.tanggalSetor}',
                        style: TextStyle(
                          fontSize: 11,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),

                      if (isDiterima)
                        Text(
                          'Diverifikasi: ${s.diverifikasiOlehNama ?? s.penerimaNama}${s.diverifikasiPada != null ? " • ${s.diverifikasiPada}" : ""}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.primary,
                          ),
                        )
                      else if (isMenunggu)
                        Text(
                          'Petugas Dituju: ${s.penerimaNama}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        )
                      else if (isDitolak)
                        Text(
                          'Ditolak oleh: ${s.diverifikasiOlehNama ?? s.penerimaNama}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.roseDanger,
                          ),
                        ),

                      if (s.catatanVerifikasi != null &&
                          s.catatanVerifikasi!.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.roseDanger.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Catatan Verifikator: ${s.catatanVerifikasi}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.roseDanger,
                            ),
                          ),
                        ),

                      if (s.keterangan.isNotEmpty && s.keterangan != '-')
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'Catatan Wali: ${s.keterangan}',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontStyle: FontStyle.italic,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),

                      // Action buttons (only when Menunggu Verifikasi)
                      if (s.canEdit || s.canDelete) ...[
                        const SizedBox(height: 8),
                        Divider(height: 1, color: colorScheme.outlineVariant),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (s.canEdit)
                              TextButton.icon(
                                icon: AppIcon(
                                  icon: HugeIcons.strokeRoundedPencilEdit01,
                                  size: 15,
                                  color: colorScheme.primary,
                                ),
                                label: Text(
                                  'Edit',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                onPressed: () {
                                  _openEditSetoranSheet(s);
                                },
                              ),
                            if (s.canDelete) ...[
                              const SizedBox(width: 8),
                              TextButton.icon(
                                icon: const AppIcon(
                                  icon: HugeIcons.strokeRoundedCancelCircle,
                                  size: 15,
                                  color: AppColors.roseDanger,
                                ),
                                label: const Text(
                                  'Batalkan',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.roseDanger,
                                  ),
                                ),
                                onPressed: () async {
                                  final kasProvider = context
                                      .read<KasProvider>();
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (c) => AlertDialog(
                                      title: const Text(
                                        'Batalkan Pengajuan Setoran?',
                                      ),
                                      content: Text(
                                        'Yakin ingin membatalkan pengajuan setoran ${_formatRupiah(s.jumlahSetor)} tanggal ${s.hariTanggal ?? s.tanggalSetor}?\n\nStatus uang akan dikembalikan ke sisa di tangan Wali Kelas.',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(c, false),
                                          child: const Text('Tutup'),
                                        ),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                AppColors.roseDanger,
                                          ),
                                          onPressed: () =>
                                              Navigator.pop(c, true),
                                          child: const Text('Batalkan Setoran'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    await kasProvider.hapusSetoran(
                                      id: s.id,
                                      ruanganId: s.ruanganId,
                                    );
                                  }
                                },
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              }),
          ] else ...[
            // Daftar Riwayat Penarikan
            if (kas.isLoading)
              const ShimmerLoadingList(count: 3, height: 90)
            else if (riwayat == null || riwayat.penarikanList.isEmpty)
              const GlassCard(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'Belum ada riwayat penarikan tunai dari tabungan kas ini.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              ...riwayat.penarikanList.map((p) {
                return GlassCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.amberAccent.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const AppIcon(
                                  icon: HugeIcons.strokeRoundedArrowUpRight01,
                                  size: 16,
                                  color: AppColors.amberAccent,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '- ${_formatRupiah(p.nominal)}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.amberAccent,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.amberAccent.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              p.kategori,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.amberAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            p.kodeTransaksi,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const Text(
                            ' • ',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          Expanded(
                            child: Text(
                              p.hariTanggal ?? p.tanggal,
                              style: TextStyle(
                                fontSize: 11,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Petugas Pencair: ${p.petugasNama}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (p.keterangan.isNotEmpty && p.keterangan != '-')
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'Keperluan: ${p.keterangan}',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontStyle: FontStyle.italic,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppIcon(
                              icon: HugeIcons.strokeRoundedCheckmarkCircle01,
                              size: 13,
                              color: colorScheme.onPrimaryContainer,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Uang fisik kembali ke tangan Wali Ruangan',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
    String label,
    String value,
    Color color,
    bool isDark, {
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final content = Column(
      children: [
        Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w500,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );

    return Expanded(
      child: onTap != null
          ? InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: content,
              ),
            )
          : content,
    );
  }
}
