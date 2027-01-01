import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/kategori_produk_model.dart';
import '../../../providers/pos_provider.dart';
import '../../../providers/produk_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/status_badge_chip.dart';

class KategoriScreen extends StatefulWidget {
  const KategoriScreen({super.key});

  @override
  State<KategoriScreen> createState() => _KategoriScreenState();
}

class _KategoriScreenState extends State<KategoriScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProdukProvider>().fetchKategoris();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showFormSheet({KategoriProdukModel? kategori}) async {
    final isEdit = kategori != null;
    final formKey = GlobalKey<FormState>();
    final namaCtrl = TextEditingController(text: kategori?.namaKategori ?? '');
    final ketCtrl = TextEditingController(text: kategori?.keterangan ?? '');
    bool isActive = kategori?.isActive ?? true;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final prov = ctx.watch<ProdukProvider>();
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Theme.of(ctx).colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    isEdit ? 'Edit Kategori Produk' : 'Tambah Kategori Baru',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: namaCtrl,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nama Kategori',
                      hintText: 'Misal: Kitab Kuning, Seragam, ATK, Konsumsi',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Nama kategori wajib diisi.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: ketCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Keterangan (Opsional)',
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Status Aktif',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                    subtitle: const Text(
                      'Kategori aktif tampil pada filter Kasir POS',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: isActive,
                    onChanged: (v) => setModalState(() => isActive = v),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: prov.isSubmitting
                        ? null
                        : () async {
                            if (!formKey.currentState!.validate()) return;
                            HapticHelper.medium();
                            final msg = await ctx
                                .read<ProdukProvider>()
                                .saveKategori(
                                  id: kategori?.id,
                                  nama: namaCtrl.text.trim(),
                                  keterangan: ketCtrl.text.trim(),
                                  isActive: isActive,
                                );
                            if (!ctx.mounted) return;
                            final err =
                                ctx.read<ProdukProvider>().errorMessage ??
                                'Gagal menyimpan kategori.';
                            if (msg != null) {
                              HapticHelper.confirmSuccess();
                              Navigator.pop(ctx);
                              if (!mounted) return;
                              context.read<PosProvider>().fetchKatalog();
                              ScaffoldMessenger.of(
                                context,
                              ).showSnackBar(SnackBar(content: Text(msg)));
                            } else {
                              HapticHelper.warning();
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(err),
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.error,
                                ),
                              );
                            }
                          },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    icon: prov.isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_rounded),
                    label: Text(
                      prov.isSubmitting
                          ? 'Menyimpan...'
                          : (isEdit ? 'Simpan Perubahan' : 'Tambah Kategori'),
                      style: const TextStyle(fontWeight: FontWeight.w800),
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

  Future<void> _confirmDelete(KategoriProdukModel k) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Kategori?'),
        content: Text(
          k.produksCount > 0
              ? 'Kategori "${k.namaKategori}" masih digunakan oleh ${k.produksCount} produk. Pindahkan produk ke kategori lain terlebih dahulu sebelum menghapus.'
              : 'Kategori "${k.namaKategori}" akan dihapus permanen. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          if (k.produksCount == 0)
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Hapus'),
            ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    final msg = await context.read<ProdukProvider>().deleteKategori(k.id);
    if (!mounted) return;
    if (msg != null) {
      HapticHelper.warning();
      context.read<PosProvider>().fetchKatalog();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.read<ProdukProvider>().errorMessage ??
                'Gagal menghapus kategori.',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ProdukProvider>();
    final cs = Theme.of(context).colorScheme;
    final q = _query.trim().toLowerCase();
    final list = prov.kategoris.where((k) {
      if (q.isEmpty) return true;
      return k.namaKategori.toLowerCase().contains(q) ||
          (k.keterangan?.toLowerCase().contains(q) ?? false);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kategori Produk',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: prov.fetchKategoris,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showFormSheet(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Kategori Baru'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final hPad = ResponsiveLayout.horizontalPadding(constraints.maxWidth);
          final effectiveWidth = constraints.maxWidth.clamp(0.0, 1160.0);
          final columns = ResponsiveLayout.gridColumns(
            effectiveWidth - hPad * 2,
            minCardWidth: 340,
            maxColumns: 3,
          );

          return ResponsiveCenter(
            maxWidth: 1160,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 10),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Cari nama kategori...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      isDense: true,
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                    ),
                  ),
                ),
                Expanded(
                  child: prov.isLoading && prov.kategoris.isEmpty
                      ? Padding(
                          padding: EdgeInsets.all(hPad),
                          child: const ShimmerLoadingList(count: 5),
                        )
                      : list.isEmpty
                      ? const EmptyStateView(
                          icon: Icons.category_outlined,
                          title: 'Belum Ada Kategori',
                          description:
                              'Tekan tombol "Kategori Baru" untuk menambahkan kelompok produk koperasi.',
                        )
                      : RefreshIndicator(
                          onRefresh: prov.fetchKategoris,
                          child: ResponsiveMultiColumnList(
                            columns: columns,
                            padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 88),
                            itemCount: list.length,
                            itemBuilder: (ctx, i) {
                              final k = list[i];
                              return GlassCard(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 42,
                                          height: 42,
                                          decoration: BoxDecoration(
                                            color: k.isActive
                                                ? cs.primaryContainer
                                                : cs.surfaceContainerHighest,
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.category_rounded,
                                            color: k.isActive
                                                ? cs.primary
                                                : cs.onSurfaceVariant,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                k.namaKategori,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 14.5,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                k.keterangan?.isNotEmpty == true
                                                    ? k.keterangan!
                                                    : 'Slug: ${k.slug}',
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  color: cs.onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            StatusBadgeChip(
                                              label: k.isActive
                                                  ? 'Aktif'
                                                  : 'Nonaktif',
                                              tone: k.isActive
                                                  ? BadgeTone.success
                                                  : BadgeTone.neutral,
                                              fontSize: 10,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${k.produksCount} produk',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: cs.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: [
                                        ActionChip(
                                          avatar: const Icon(
                                            Icons.edit_outlined,
                                            size: 16,
                                          ),
                                          label: const Text('Edit'),
                                          onPressed: () =>
                                              _showFormSheet(kategori: k),
                                        ),
                                        ActionChip(
                                          avatar: Icon(
                                            k.isActive
                                                ? Icons.visibility_off_outlined
                                                : Icons.visibility_outlined,
                                            size: 16,
                                          ),
                                          label: Text(
                                            k.isActive
                                                ? 'Nonaktifkan'
                                                : 'Aktifkan',
                                          ),
                                          onPressed: () async {
                                            HapticHelper.light();
                                            final msg = await prov
                                                .toggleKategoriStatus(k.id);
                                            if (!context.mounted) return;
                                            if (msg != null) {
                                              context
                                                  .read<PosProvider>()
                                                  .fetchKatalog();
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(content: Text(msg)),
                                              );
                                            }
                                          },
                                        ),
                                        ActionChip(
                                          avatar: Icon(
                                            Icons.delete_outline_rounded,
                                            size: 16,
                                            color: cs.error,
                                          ),
                                          label: Text(
                                            'Hapus',
                                            style: TextStyle(color: cs.error),
                                          ),
                                          onPressed: () => _confirmDelete(k),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
