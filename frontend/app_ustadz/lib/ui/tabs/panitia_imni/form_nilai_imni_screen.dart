import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../data/models/panitia_imni_model.dart';
import '../../../providers/panitia_imni_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/shimmer_loading.dart';

class FormNilaiImniScreen extends StatefulWidget {
  final int ruanganId;
  final int jadwalUjianId;
  final String mapelName;
  final String ruanganName;
  final String? ujianName;

  const FormNilaiImniScreen({
    super.key,
    required this.ruanganId,
    required this.jadwalUjianId,
    required this.mapelName,
    required this.ruanganName,
    this.ujianName,
  });

  @override
  State<FormNilaiImniScreen> createState() => _FormNilaiImniScreenState();
}

class _FormNilaiImniScreenState extends State<FormNilaiImniScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PanitiaImniProvider>().fetchNilaiData(
        ruanganId: widget.ruanganId,
        jadwalUjianId: widget.jadwalUjianId,
      );
    });
  }

  Future<void> _handleSave(String action) async {
    FocusScope.of(context).unfocus();
    HapticHelper.medium();

    final provider = context.read<PanitiaImniProvider>();
    final invalidMurid = provider.nilaiMuridList.where(
      (m) => m.nilai != null && (m.nilai! < 0 || m.nilai! > 100),
    );
    if (invalidMurid.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Nilai ${invalidMurid.first.nama} harus berada di rentang 0 - 100.',
          ),
          backgroundColor: AppColors.roseDanger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
      return;
    }

    final isPublish = (action == 'publish');
    if (isPublish) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text('Publikasikan Nilai IMNI?'),
          content: const Text(
            'Nilai yang dipublikasikan akan resmi tercatat pada hasil ujian IMNI dan tampil pada leger nilai. Lanjutkan?',
            style: TextStyle(fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark
                    ? AppColors.primaryDark
                    : AppColors.primaryLight,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Ya, Publikasikan'),
            ),
          ],
        ),
      );
      if (confirm != true || !mounted) return;
    }

    final success = await provider.simpanNilai(
      action: action,
      ruanganId: widget.ruanganId,
      jadwalUjianId: widget.jadwalUjianId,
    );

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isPublish
                ? 'Nilai IMNI resmi dipublikasikan!'
                : 'Draf nilai IMNI berhasil disimpan.',
          ),
          backgroundColor: AppColors.hadirTextLight,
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
            provider.errorMessage ?? 'Gagal menyimpan nilai peserta IMNI.',
          ),
          backgroundColor: AppColors.roseDanger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<PanitiaImniProvider>();

    return Scaffold(
      appBar: CustomAppBar(
        titleText: widget.mapelName,
        subtitleText:
            '${widget.ruanganName} • ${widget.ujianName ?? "Ujian IMNI"}',
      ),
      body: Stack(
        children: [
          if (provider.isLoadingNilai && provider.nilaiMuridList.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: ShimmerLoadingList(count: 6, height: 74),
            )
          else if (provider.nilaiMuridList.isEmpty)
            const Center(
              child: Text(
                'Tidak ada peserta IMNI ditemukan untuk ruangan ini.',
              ),
            )
          else
            RefreshIndicator(
              onRefresh: () => provider.fetchNilaiData(
                ruanganId: widget.ruanganId,
                jadwalUjianId: widget.jadwalUjianId,
              ),
              child: ListView.builder(
                padding: EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  110 + MediaQuery.of(context).padding.bottom,
                ),
                itemCount: provider.nilaiMuridList.length,
                itemBuilder: (context, index) {
                  final murid = provider.nilaiMuridList[index];

                  return _MuridNilaiImniCard(
                    key: ValueKey(
                      'imni_murid_${murid.muridId}_${widget.jadwalUjianId}',
                    ),
                    murid: murid,
                    index: index,
                    isDark: isDark,
                    onScoreChanged: (score) {
                      provider.updateNilaiMurid(murid.muridId, score);
                    },
                  );
                },
              ),
            ),

          // Bottom Action Bar (Simpan Draf & Publikasikan) - Identik dengan FormNilaiScreen
          if (provider.nilaiMuridList.isNotEmpty)
            Positioned(
              left: 16,
              right: 16,
              bottom: 16 + MediaQuery.of(context).padding.bottom,
              child: GlassCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: provider.isSavingNilai
                            ? null
                            : () => _handleSave('draft'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Simpan Draf'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: provider.isSavingNilai
                            ? null
                            : () => _handleSave('publish'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: isDark
                              ? AppColors.primaryDark
                              : AppColors.primaryLight,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: provider.isSavingNilai
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Publikasikan',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MuridNilaiImniCard extends StatefulWidget {
  final NilaiImniMuridItem murid;
  final int index;
  final bool isDark;
  final ValueChanged<double?> onScoreChanged;

  const _MuridNilaiImniCard({
    super.key,
    required this.murid,
    required this.index,
    required this.isDark,
    required this.onScoreChanged,
  });

  @override
  State<_MuridNilaiImniCard> createState() => _MuridNilaiImniCardState();
}

class _MuridNilaiImniCardState extends State<_MuridNilaiImniCard> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  static String _formatNilai(double? val) {
    if (val == null) return '';
    if (val == val.roundToDouble()) {
      return val.toInt().toString();
    }
    return val.toString();
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _formatNilai(widget.murid.nilai));
    _focusNode = FocusNode();
  }

  @override
  void didUpdateWidget(covariant _MuridNilaiImniCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.murid.muridId != widget.murid.muridId) {
      _controller.text = _formatNilai(widget.murid.nilai);
    } else if (!_focusNode.hasFocus) {
      final currentParsed = double.tryParse(
        _controller.text.trim().replaceAll(',', '.'),
      );
      if (currentParsed != widget.murid.nilai) {
        _controller.text = _formatNilai(widget.murid.nilai);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final murid = widget.murid;
    final isDark = widget.isDark;
    final isFieldEnabled = !murid.isLocked;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Avatar nomor meja / nomor urut
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.surfaceContainerHighDark
                  : AppColors.surfaceContainerHighLight,
              borderRadius: BorderRadius.circular(18 * 0.55),
            ),
            alignment: Alignment.center,
            child: Text(
              murid.nomorMeja != null
                  ? '${murid.nomorMeja}'
                  : '${widget.index + 1}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Nama, Identitas & Status
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  murid.nama,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'NISM: ${murid.nism}',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? const Color(0xFF8D9387)
                        : const Color(0xFF73796E),
                  ),
                ),
                const SizedBox(height: 3),
                if (murid.isLocked)
                  Text(
                    '🔒 ${murid.lockReason ?? "Belum lunas tagihan IMNI"}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.roseDanger,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                else
                  Text(
                    murid.isPublished
                        ? '✓ Terpublikasi di Leger IMNI'
                        : (murid.nilai != null
                              ? 'Draf Belum Dipublikasikan'
                              : 'Belum Diisi'),
                    style: TextStyle(
                      fontSize: 11,
                      color: murid.isPublished
                          ? AppColors.hadirTextLight
                          : (murid.nilai != null
                                ? AppColors.amberAccent
                                : Colors.grey),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Input Field Nilai (Identik dengan FormNilaiScreen)
          SizedBox(
            width: 80,
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              enabled: isFieldEnabled,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: murid.isLocked ? 'Kunci' : '0-100',
                hintStyle: TextStyle(
                  fontSize: 11,
                  color: murid.isLocked ? AppColors.roseDanger : Colors.grey,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                filled: true,
                fillColor: (isDark ? Colors.white : Colors.black).withValues(
                  alpha: murid.isLocked ? 0.02 : 0.05,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: isDark
                        ? AppColors.outlineDark
                        : AppColors.outlineLight,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: murid.nilai != null
                        ? AppColors.primaryLight
                        : (isDark
                              ? AppColors.outlineDark
                              : AppColors.outlineLight),
                  ),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color:
                        (isDark
                                ? AppColors.outlineDark
                                : AppColors.outlineLight)
                            .withValues(alpha: 0.5),
                  ),
                ),
              ),
              onChanged: (val) {
                final clean = val.trim().replaceAll(',', '.');
                if (clean.isEmpty) {
                  widget.onScoreChanged(null);
                  setState(() {});
                  return;
                }
                final score = double.tryParse(clean);
                if (score != null) {
                  widget.onScoreChanged(score);
                  setState(() {});
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
