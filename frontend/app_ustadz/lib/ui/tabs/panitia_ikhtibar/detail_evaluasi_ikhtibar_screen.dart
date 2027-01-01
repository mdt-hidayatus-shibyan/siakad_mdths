import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:mdt_hidayatus_shibyan_mobile/ui/widgets/app_icon.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/panitia_ikhtibar_model.dart';
import '../../../providers/panitia_ikhtibar_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/glass_card.dart';

class DetailEvaluasiIkhtibarScreen extends StatelessWidget {
  final EvaluasiIkhtibarItem initialItem;
  final void Function(BuildContext sheetContext, EvaluasiIkhtibarItem item)?
  onEdit;
  final Future<bool> Function(
    BuildContext dialogContext,
    EvaluasiIkhtibarItem item,
  )?
  onDelete;

  const DetailEvaluasiIkhtibarScreen({
    super.key,
    required this.initialItem,
    this.onEdit,
    this.onDelete,
  });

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
    final mutedColor = isDark
        ? const Color(0xFF8D9387)
        : const Color(0xFF73796E);

    // Ambil versi terbaru dari provider bila baru saja diedit
    final provider = context.watch<PanitiaIkhtibarProvider>();
    final item = provider.evaluasiItems.firstWhere(
      (e) => e.id == initialItem.id,
      orElse: () => initialItem,
    );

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

    return Scaffold(
      appBar: CustomAppBar(
        titleText: 'Detail Evaluasi',
        subtitleText: '${item.tahapLabel} • ${item.tanggalEvaluasiLabel}',
      ),
      body: ResponsiveCenter(
        maxWidth: 840,
        child: Column(
          children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                (item.canEdit ? 20 : 32) + MediaQuery.of(context).padding.bottom,
              ),
              children: [
                // 1. Kartu Header & Metadata
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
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
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: badgeColor,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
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
                                  size: 12,
                                  color: stageColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  item.tahapLabel,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: stageColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SelectableText(
                        item.judul,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 10),
                      _buildMetaRow(
                        icon: HugeIcons.strokeRoundedUser,
                        label: 'Penginput',
                        value: item.penginputNama,
                        mutedColor: mutedColor,
                      ),
                      const SizedBox(height: 6),
                      _buildMetaRow(
                        icon: HugeIcons.strokeRoundedHierarchySquare02,
                        label: 'Bidang / Divisi',
                        value:
                            (item.namaDivisi != null &&
                                item.namaDivisi!.isNotEmpty)
                            ? item.namaDivisi!
                            : 'Umum / Panitia Ikhtibar (BPH)',
                        mutedColor: mutedColor,
                      ),
                      const SizedBox(height: 6),
                      _buildMetaRow(
                        icon: HugeIcons.strokeRoundedCalendar01,
                        label: 'Tanggal',
                        value: item.tanggalEvaluasiLabel,
                        mutedColor: mutedColor,
                      ),
                      const SizedBox(height: 6),
                      _buildMetaRow(
                        icon: HugeIcons.strokeRoundedSystemUpdate01,
                        label: 'Diperbarui',
                        value: item.diperbaruiLabel,
                        mutedColor: mutedColor,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 2. Isi Lengkap Catatan Evaluasi
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AppIcon(
                            icon: HugeIcons.strokeRoundedNote01,
                            size: 18,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Catatan Evaluasi Jalannya Ikhtibar',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      SelectableText(
                        item.catatanEvaluasi,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.6,
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.92)
                              : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),

                // 3. Saran / Rekomendasi Perbaikan (Jika Ada)
                if (item.saranPerbaikan != null &&
                    item.saranPerbaikan!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(
                        alpha: isDark ? 0.14 : 0.08,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: primaryColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AppIcon(
                              icon: HugeIcons.strokeRoundedIdea01,
                              size: 18,
                              color: primaryColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Saran / Rekomendasi Perbaikan',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SelectableText(
                          item.saranPerbaikan!,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.55,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Bottom Action Bar (Edit & Hapus bila pemilik / admin)
          if (item.canEdit && (onEdit != null || onDelete != null))
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    if (onDelete != null) ...[
                      OutlinedButton.icon(
                        onPressed: () async {
                          HapticHelper.medium();
                          final deleted = await onDelete!(context, item);
                          if (deleted && context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.roseDanger,
                          side: BorderSide(
                            color: AppColors.roseDanger.withValues(alpha: 0.5),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const AppIcon(
                          icon: HugeIcons.strokeRoundedDelete02,
                          size: 18,
                        ),
                        label: const Text(
                          'Hapus',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    if (onEdit != null)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            HapticHelper.light();
                            onEdit!(context, item);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const AppIcon(icon: HugeIcons.strokeRoundedPencilEdit01, size: 18),
                          label: const Text(
                            'Edit Catatan Evaluasi',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
      ),
    );
  }

  Widget _buildMetaRow({
    required List<List<dynamic>> icon,
    required String label,
    required String value,
    required Color mutedColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppIcon(icon: icon, size: 14, color: mutedColor),
        const SizedBox(width: 6),
        SizedBox(
          width: 96,
          child: Text(
            label,
            style: TextStyle(fontSize: 11.5, color: mutedColor),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
