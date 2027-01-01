import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:mdt_hidayatus_shibyan_mobile/ui/widgets/app_icon.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../data/models/presensi_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/presensi_provider.dart';

class CheckinUstadzSheet extends StatefulWidget {
  final SesiPresensiUstadzItem sesi;
  final DateTime? tanggal;

  const CheckinUstadzSheet({super.key, required this.sesi, this.tanggal});

  static Future<void> show(
    BuildContext context,
    SesiPresensiUstadzItem sesi, [
    DateTime? tanggal,
  ]) {
    HapticHelper.light();
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CheckinUstadzSheet(sesi: sesi, tanggal: tanggal),
    );
  }

  @override
  State<CheckinUstadzSheet> createState() => _CheckinUstadzSheetState();
}

class _CheckinUstadzSheetState extends State<CheckinUstadzSheet> {
  late String _selectedStatus;
  int? _selectedBadalId;
  int? _selectedUstadzId;
  late final TextEditingController _ketController;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.sesi.sudahCheckin ? widget.sesi.status : 'Hadir';
    _selectedBadalId = widget.sesi.ustadzPenggantiId;
    if (widget.sesi.daftarUstadz.isNotEmpty) {
      _selectedUstadzId = widget.sesi.daftarUstadz.first.id;
    }
    _ketController = TextEditingController(text: widget.sesi.keterangan ?? '');
  }

  @override
  void dispose() {
    _ketController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<PresensiProvider>();
    final isWaliRuangan =
        context.watch<AuthProvider>().user?.isWaliRuangan ?? false;
    final isBadalNeeded =
        _selectedStatus == 'Izin' ||
        _selectedStatus == 'Sakit' ||
        _selectedStatus == 'Kosong';

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom:
            MediaQuery.of(context).viewInsets.bottom +
            MediaQuery.of(context).padding.bottom +
            24,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161E16) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle Bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            Text(
              widget.sesi.isEvent
                  ? 'Presensi Ustadz - Kegiatan'
                  : (widget.sesi.isMilikWali
                        ? 'Presensi Ustadz (Kelas Binaan)'
                        : 'Check-In Presensi Mengajar'),
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.sesi.isEvent
                  ? '${widget.sesi.namaKegiatan ?? "Kegiatan"} • Sesi ${widget.sesi.sesi ?? ""}'
                  : 'Guru: ${widget.sesi.guruPengajar} • ${widget.sesi.mapel} - ${widget.sesi.ruangan} (${widget.sesi.jam})',
              style: TextStyle(
                fontSize: 12,
                color: isDark
                    ? const Color(0xFF8D9387)
                    : const Color(0xFF73796E),
              ),
            ),
            if (widget.sesi.isBebasKbm) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.amberAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.amberAccent.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    const AppIcon(
                      icon: HugeIcons.strokeRoundedPauseCircle,
                      color: AppColors.amberAccent,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Sesi Bebas KBM',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.amberAccent,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.sesi.keteranganBebasKbm != null &&
                                    widget.sesi.keteranganBebasKbm!.isNotEmpty
                                ? widget.sesi.keteranganBebasKbm!
                                : 'Tidak ada keberlakuan presensi mengajar pada jam ini.',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? Colors.white70
                                  : const Color(0xFF78350F),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),

            // Pilihan Ustadz jika Team Teaching (hanya untuk Wali Ruangan; non-Wali selalu check-in mandiri)
            if (isWaliRuangan &&
                widget.sesi.isTeamTeaching &&
                widget.sesi.daftarUstadz.length > 1) ...[
              const Text(
                'Pilih Guru Pengampu:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.sesi.daftarUstadz.map((u) {
                  final isSelected = _selectedUstadzId == u.id;
                  return ChoiceChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (u.isUtama) ...[
                          const AppIcon(
                            icon: HugeIcons.strokeRoundedStar,
                            size: 14,
                            color: Colors.amber,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(u.nama),
                      ],
                    ),
                    selected: isSelected,
                    onSelected: (val) {
                      if (val) {
                        setState(() {
                          _selectedUstadzId = u.id;
                          if (u.sudahCheckin) {
                            _selectedStatus = u.status;
                          }
                        });
                      }
                    },
                    selectedColor: isDark
                        ? AppColors.primaryDark.withValues(alpha: 0.25)
                        : AppColors.primaryLight.withValues(alpha: 0.15),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      color: isSelected
                          ? (isDark
                                ? AppColors.primaryDark
                                : AppColors.primaryLight)
                          : (isDark ? Colors.white70 : Colors.black87),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],

            // Status Radio/Chips
            const Text(
              'Pilih Status Kehadiran:',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['Hadir', 'Izin', 'Sakit', 'Alpha'].map((st) {
                final isSelected = _selectedStatus == st;
                return ChoiceChip(
                  label: Text(st),
                  selected: isSelected,
                  onSelected: (val) {
                    if (val) {
                      setState(() => _selectedStatus = st);
                    }
                  },
                  selectedColor: st == 'Hadir'
                      ? (isDark
                            ? AppColors.hadirBgDark
                            : AppColors.hadirBgLight)
                      : (isDark
                            ? const Color(0xFF451A03)
                            : const Color(0xFFFEF3C7)),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: isSelected
                        ? (st == 'Hadir'
                              ? (isDark
                                    ? AppColors.hadirTextDark
                                    : AppColors.hadirTextLight)
                              : (isDark
                                    ? AppColors.sakitTextDark
                                    : AppColors.sakitTextLight))
                        : (isDark ? Colors.white70 : Colors.black87),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Ustadz Pengganti (Badal) Dropdown (Hanya jika KBM Reguler & butuh badal)
            if (isBadalNeeded && !widget.sesi.isEvent) ...[
              const Text(
                'Guru Badal / Pengganti (Opsional):',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<int?>(
                initialValue: _selectedBadalId,
                isExpanded: true,
                decoration: InputDecoration(
                  hintText: 'Pilih Ustadz Pengganti...',
                  prefixIcon: const AppIcon(icon: HugeIcons.strokeRoundedArrowDataTransferHorizontal),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Tanpa Guru Badal (Kosong)'),
                  ),
                  ...provider.daftarBadalList.map((u) {
                    return DropdownMenuItem<int?>(
                      value: u.id,
                      child: Text(u.namaLengkap),
                    );
                  }),
                ],
                onChanged: (val) {
                  setState(() => _selectedBadalId = val);
                },
              ),
              const SizedBox(height: 14),
            ],

            // Keterangan Text Field
            const Text(
              'Catatan / Keterangan (Opsional):',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _ketController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText:
                    'Contoh: Hadir tepat waktu / Izin keperluan keluarga...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
            const SizedBox(height: 22),

            // Save Button
            ElevatedButton.icon(
              onPressed: provider.isCheckingInUstadz
                  ? null
                  : () async {
                      final navigator = Navigator.of(context);
                      final messenger = ScaffoldMessenger.of(context);
                      final bool success;
                      if (widget.sesi.isEvent) {
                        success = await provider.checkinKegiatanUstadz(
                          kalendarId: widget.sesi.kalendarPendidikanId ?? 0,
                          sesi: widget.sesi.sesi ?? '',
                          status: _selectedStatus,
                          keterangan: _ketController.text.trim(),
                          customDate: widget.tanggal,
                        );
                      } else {
                        success = await provider.checkinUstadz(
                          jadwalId: widget.sesi.jadwalId,
                          ustadzId: isWaliRuangan ? _selectedUstadzId : null,
                          status: _selectedStatus,
                          ustadzPenggantiId: _selectedBadalId,
                          keterangan: _ketController.text.trim(),
                        );
                      }

                      if (!mounted) return;
                      navigator.pop(success);
                      if (success) {
                        final msg = widget.sesi.isEvent
                            ? 'Presensi Ustadz sesi ${widget.sesi.sesi} (${widget.sesi.namaKegiatan ?? "Kegiatan"}) berhasil disimpan!'
                            : 'Presensi sesi ${widget.sesi.mapel} berhasil disimpan!';
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(msg),
                            backgroundColor: AppColors.hadirTextLight,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        );
                      } else {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              provider.errorMessage ??
                                  'Gagal menyimpan check-in.',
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
              icon: provider.isCheckingInUstadz
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const AppIcon(icon: HugeIcons.strokeRoundedTick02, size: 18),
              label: Text(
                provider.isCheckingInUstadz
                    ? 'Menyimpan...'
                    : (widget.sesi.isEvent
                          ? 'Simpan Presensi Kegiatan'
                          : 'Simpan Presensi Mengajar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
