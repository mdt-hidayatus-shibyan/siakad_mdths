import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../data/models/pelanggan_koperasi_model.dart';
import '../../../providers/pos_provider.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/segmented_tab_bar.dart';
import '../../widgets/status_badge_chip.dart';

class PilihPelangganSheet extends StatefulWidget {
  const PilihPelangganSheet({super.key});

  @override
  State<PilihPelangganSheet> createState() => _PilihPelangganSheetState();
}

class _PilihPelangganSheetState extends State<PilihPelangganSheet> {
  int _tab = 1; // 0: Umum, 1: Murid, 2: Ustadz
  final _searchCtrl = TextEditingController();
  final _umumCtrl = TextEditingController();
  Timer? _debounce;
  bool _loading = false;
  List<PelangganKoperasiModel> _results = [];

  @override
  void initState() {
    super.initState();
    final pos = context.read<PosProvider>();
    _umumCtrl.text = pos.namaPelangganUmum;
    if (pos.jenisPelanggan == 'Umum') _tab = 0;
    if (pos.jenisPelanggan == 'Murid') _tab = 1;
    if (pos.jenisPelanggan == 'Ustadz') _tab = 2;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _umumCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String q) {
    _debounce?.cancel();
    if (q.trim().isEmpty) {
      setState(() => _results = []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      setState(() => _loading = true);
      try {
        final tipe = _tab == 1 ? 'Murid' : 'Ustadz';
        final list = await context.read<PosProvider>().cariPelanggan(
          tipe,
          q.trim(),
        );
        if (mounted) setState(() => _results = list);
      } finally {
        if (mounted) setState(() => _loading = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.82,
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Pilih Pelanggan',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            SegmentedTabBar(
              margin: EdgeInsets.zero,
              items: const [
                SegmentedTabItem(
                  activeIcon: Icons.person_rounded,
                  inactiveIcon: Icons.person_outline_rounded,
                  label: 'Umum',
                ),
                SegmentedTabItem(
                  activeIcon: Icons.school_rounded,
                  inactiveIcon: Icons.school_outlined,
                  label: 'Murid',
                ),
                SegmentedTabItem(
                  activeIcon: Icons.badge_rounded,
                  inactiveIcon: Icons.badge_outlined,
                  label: 'Ustadz',
                ),
              ],
              selectedIndex: _tab,
              onTabChanged: (idx) {
                HapticHelper.segmentTick();
                setState(() {
                  _tab = idx;
                  _results = [];
                  _searchCtrl.clear();
                });
              },
            ),
            const SizedBox(height: 14),
            if (_tab == 0) ...[
              TextField(
                controller: _umumCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Pelanggan Umum (Opsional)',
                  hintText: 'Kosongkan untuk "Pelanggan Umum"',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  context.read<PosProvider>().setPelangganUmum(_umumCtrl.text);
                  Navigator.pop(context);
                },
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text('Gunakan Pelanggan Umum'),
              ),
            ] else ...[
              TextField(
                controller: _searchCtrl,
                autofocus: true,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  labelText: _tab == 1
                      ? 'Cari Nama Murid atau NISM'
                      : 'Cari Nama Ustadz atau NIGM',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _results = []);
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_results.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Text(
                    _searchCtrl.text.isEmpty
                        ? 'Ketik nama atau nomor induk untuk mencari pelanggan & cek saldo tabungan.'
                        : 'Data pelanggan tidak ditemukan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _results.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (ctx, i) {
                      final p = _results[i];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 6),
                        leading: AppAvatar(
                          imageUrl: p.fotoUrl,
                          name: p.nama,
                          radius: 22,
                        ),
                        title: Text(
                          p.nama,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${p.identitas} • ${p.kelas}',
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                if (p.adaTabungan)
                                  StatusBadgeChip(
                                    label:
                                        'Tabungan: ${CurrencyHelper.formatRupiah(p.saldoTabungan)}',
                                    tone: BadgeTone.success,
                                    fontSize: 10.5,
                                  )
                                else
                                  const StatusBadgeChip(
                                    label: 'Belum Ada Tabungan',
                                    tone: BadgeTone.neutral,
                                    fontSize: 10.5,
                                  ),
                                if (p.adaHutang)
                                  StatusBadgeChip(
                                    label:
                                        'Hutang: ${CurrencyHelper.formatRupiah(p.totalHutang)}',
                                    tone: BadgeTone.warning,
                                    fontSize: 10.5,
                                  ),
                              ],
                            ),
                          ],
                        ),
                        onTap: () async {
                          HapticHelper.light();
                          await context.read<PosProvider>().selectPelanggan(p);
                          if (context.mounted) Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
