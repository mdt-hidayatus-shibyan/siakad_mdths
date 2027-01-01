import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/pembelian_koperasi_model.dart';
import '../../../data/models/produk_koperasi_model.dart';
import '../../../providers/dashboard_provider.dart';
import '../../../providers/pembelian_provider.dart';
import '../../../providers/pos_provider.dart';
import '../../../providers/produk_provider.dart';
import '../../../providers/stok_provider.dart';
import '../../widgets/glass_card.dart';
import '../pos/barcode_scanner_screen.dart';

class _DraftKulakanItem {
  final int produkId;
  final String kodeProduk;
  final String namaProduk;
  final String satuan;
  int jumlah;
  double hargaBeli;
  double hargaJual;

  _DraftKulakanItem({
    required this.produkId,
    required this.kodeProduk,
    required this.namaProduk,
    required this.satuan,
    required this.jumlah,
    required this.hargaBeli,
    required this.hargaJual,
  });

  double get subtotal => hargaBeli * jumlah;

  Map<String, dynamic> toApiJson() => {
    'produk_id': produkId,
    'jumlah': jumlah,
    'harga_beli': hargaBeli,
    'harga_beli_satuan': hargaBeli,
    'harga_jual': hargaJual,
    'harga_jual_satuan': hargaJual,
  };
}

class FormPembelianScreen extends StatefulWidget {
  final PembelianKoperasiModel? pembelian;
  const FormPembelianScreen({super.key, this.pembelian});

  @override
  State<FormPembelianScreen> createState() => _FormPembelianScreenState();
}

class _FormPembelianScreenState extends State<FormPembelianScreen> {
  final _formKey = GlobalKey<FormState>();
  final _supplierCtrl = TextEditingController();
  final _noFakturSuppCtrl = TextEditingController();
  final _ongkirCtrl = TextEditingController(text: '0');
  final _diskonCtrl = TextEditingController(text: '0');
  final _nominalBayarCtrl = TextEditingController(text: '0');
  final _catatanCtrl = TextEditingController();

  DateTime _tanggal = DateTime.now();
  DateTime? _jatuhTempo;
  String _metode = 'Tunai_Kas';
  bool _updateHargaProduk = true;
  String? _fotoPath;

  final List<_DraftKulakanItem> _items = [];

  bool get _isEdit => widget.pembelian != null;

  @override
  void initState() {
    super.initState();
    final pb = widget.pembelian;
    if (pb != null) {
      _supplierCtrl.text = pb.supplier;
      _noFakturSuppCtrl.text = pb.nomorFakturSupplier ?? '';
      _tanggal = DateTime.tryParse(pb.tanggal) ?? DateTime.now();
      _metode = [
            'Tunai_Kas',
            'Transfer_Bank',
            'Hutang_Tempo',
          ].contains(pb.metodePembayaran)
          ? pb.metodePembayaran
          : 'Hutang_Tempo';
      _ongkirCtrl.text = pb.ongkir.round().toString();
      _diskonCtrl.text = pb.diskon.round().toString();
      _nominalBayarCtrl.text = pb.nominalBayar.round().toString();
      if (pb.tanggalJatuhTempo != null && pb.tanggalJatuhTempo!.isNotEmpty) {
        _jatuhTempo = DateTime.tryParse(pb.tanggalJatuhTempo!);
      }
      _catatanCtrl.text = pb.catatan ?? '';
      for (final d in pb.details) {
        _items.add(
          _DraftKulakanItem(
            produkId: d.produkId,
            kodeProduk: d.kodeProduk,
            namaProduk: d.namaProduk,
            satuan: d.satuan,
            jumlah: d.jumlah,
            hargaBeli: d.hargaBeliSatuan,
            hargaJual: d.hargaJualSatuan,
          ),
        );
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final prodProv = context.read<ProdukProvider>();
      if (prodProv.produks.isEmpty) {
        prodProv.fetchProduks();
      }
    });
  }

  @override
  void dispose() {
    _supplierCtrl.dispose();
    _noFakturSuppCtrl.dispose();
    _ongkirCtrl.dispose();
    _diskonCtrl.dispose();
    _nominalBayarCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  int get _totalQty => _items.fold(0, (s, e) => s + e.jumlah);
  double get _subtotalBarang => _items.fold(0.0, (s, e) => s + e.subtotal);
  double get _ongkir => CurrencyHelper.parseInput(_ongkirCtrl.text);
  double get _diskon => CurrencyHelper.parseInput(_diskonCtrl.text);
  double get _grandTotal =>
      (_subtotalBarang + _ongkir - _diskon).clamp(0, double.infinity);

  void _syncNominalBayarIfLunas() {
    if (_metode != 'Hutang_Tempo') {
      _nominalBayarCtrl.text = _grandTotal.round().toString();
    }
  }

  Future<void> _pickTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _tanggal = picked);
    }
  }

  Future<void> _pickJatuhTempo() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _jatuhTempo ?? _tanggal.add(const Duration(days: 14)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _jatuhTempo = picked);
    }
  }

  Future<void> _pickFoto(ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1600,
    );
    if (file != null) {
      setState(() => _fotoPath = file.path);
    }
  }

  Future<void> _scanProdukBarcode() async {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => const BarcodeScannerScreen(
          title: 'Scan Barcode Produk Kulakan',
        ),
      ),
    );
    if (code == null || code.isEmpty || !mounted) return;

    final produks = context.read<ProdukProvider>().produks;
    final idx = produks.indexWhere(
      (p) => p.kodeProduk.toLowerCase() == code.trim().toLowerCase(),
    );
    if (idx == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Produk dengan kode "$code" tidak ditemukan.')),
      );
      return;
    }
    _addOrEditProdukDialog(produks[idx]);
  }

  Future<void> _openProdukPickerSheet() async {
    final prodProv = context.read<ProdukProvider>();
    if (prodProv.produks.isEmpty) {
      await prodProv.fetchProduks();
    }
    if (!mounted) return;

    final searchCtrl = TextEditingController();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final q = searchCtrl.text.trim().toLowerCase();
          final list = prodProv.produks.where((p) {
            if (q.isEmpty) return true;
            return p.namaProduk.toLowerCase().contains(q) ||
                p.kodeProduk.toLowerCase().contains(q) ||
                p.kategori.toLowerCase().contains(q);
          }).toList();

          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.82,
            ),
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Pilih Barang Kulakan',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: searchCtrl,
                  onChanged: (_) => setModalState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'Cari nama barang atau SKU...',
                    prefixIcon: Icon(Icons.search_rounded),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: list.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(
                            child: Text('Produk tidak ditemukan.'),
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          itemCount: list.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (_, i) {
                            final p = list[i];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                p.namaProduk,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${p.kodeProduk} • Stok: ${p.stok} ${p.satuan} • HPP: ${CurrencyHelper.formatRupiah(p.hargaBeli)}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: const Icon(Icons.add_circle_outline),
                              onTap: () {
                                Navigator.pop(ctx);
                                _addOrEditProdukDialog(p);
                              },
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

  Future<void> _addOrEditProdukDialog(
    ProdukKoperasiModel p, {
    int? editIndex,
  }) async {
    final existingIdx =
        editIndex ?? _items.indexWhere((it) => it.produkId == p.id);
    final existing = existingIdx != -1 ? _items[existingIdx] : null;

    final qtyCtrl = TextEditingController(
      text: (existing?.jumlah ?? 10).toString(),
    );
    final beliCtrl = TextEditingController(
      text: (existing?.hargaBeli ?? p.hargaBeli).round().toString(),
    );
    final jualCtrl = TextEditingController(
      text: (existing?.hargaJual ?? p.hargaJual).round().toString(),
    );

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(p.namaProduk),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Jumlah Beli (${p.satuan})',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: beliCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga Beli Satuan / HPP (Rp)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: jualCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga Jual Eceran Baru (Rp)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
              final beli = CurrencyHelper.parseInput(beliCtrl.text);
              final jual = CurrencyHelper.parseInput(jualCtrl.text);
              if (qty <= 0) return;

              setState(() {
                final draft = _DraftKulakanItem(
                  produkId: p.id,
                  kodeProduk: p.kodeProduk,
                  namaProduk: p.namaProduk,
                  satuan: p.satuan,
                  jumlah: qty,
                  hargaBeli: beli,
                  hargaJual: jual > 0 ? jual : p.hargaJual,
                );
                if (existingIdx != -1) {
                  _items[existingIdx] = draft;
                } else {
                  _items.add(draft);
                }
                _syncNominalBayarIfLunas();
              });
              HapticHelper.light();
              Navigator.pop(ctx);
            },
            child: Text(existing != null ? 'Perbarui' : 'Tambahkan'),
          ),
        ],
      ),
    );
  }

  Future<void> _editDraftItem(int index) async {
    final item = _items[index];
    final qtyCtrl = TextEditingController(text: item.jumlah.toString());
    final beliCtrl = TextEditingController(
      text: item.hargaBeli.round().toString(),
    );
    final jualCtrl = TextEditingController(
      text: item.hargaJual.round().toString(),
    );

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit ${item.namaProduk}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Jumlah Beli (${item.satuan})',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: beliCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga Beli Satuan / HPP (Rp)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: jualCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga Jual Eceran (Rp)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
              if (qty <= 0) return;
              setState(() {
                item.jumlah = qty;
                item.hargaBeli = CurrencyHelper.parseInput(beliCtrl.text);
                item.hargaJual = CurrencyHelper.parseInput(jualCtrl.text);
                _syncNominalBayarIfLunas();
              });
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tambahkan minimal 1 barang kulakan terlebih dahulu.'),
        ),
      );
      return;
    }

    HapticHelper.medium();
    final prov = context.read<PembelianProvider>();
    final tglStr = DateFormat('yyyy-MM-dd HH:mm:ss').format(_tanggal);
    final tempoStr = _jatuhTempo != null
        ? DateFormat('yyyy-MM-dd').format(_jatuhTempo!)
        : null;
    final nomBayar = _metode == 'Hutang_Tempo'
        ? CurrencyHelper.parseInput(_nominalBayarCtrl.text)
        : (CurrencyHelper.parseInput(_nominalBayarCtrl.text) > 0
              ? CurrencyHelper.parseInput(_nominalBayarCtrl.text)
              : _grandTotal);

    PembelianKoperasiModel? result;
    if (_isEdit) {
      result = await prov.updatePembelian(
        id: widget.pembelian!.id,
        supplier: _supplierCtrl.text.trim(),
        nomorFakturSupplier: _noFakturSuppCtrl.text.trim(),
        tanggal: tglStr,
        metodePembayaran: _metode,
        ongkir: _ongkir,
        diskon: _diskon,
        nominalBayar: nomBayar,
        tanggalJatuhTempo: tempoStr,
        updateHargaProduk: _updateHargaProduk,
        catatan: _catatanCtrl.text.trim(),
        items: _items.map((e) => e.toApiJson()).toList(),
        fotoFakturPath: _fotoPath,
      );
    } else {
      result = await prov.createPembelian(
        supplier: _supplierCtrl.text.trim(),
        nomorFakturSupplier: _noFakturSuppCtrl.text.trim(),
        tanggal: tglStr,
        metodePembayaran: _metode,
        ongkir: _ongkir,
        diskon: _diskon,
        nominalBayar: nomBayar,
        tanggalJatuhTempo: tempoStr,
        updateHargaProduk: _updateHargaProduk,
        catatan: _catatanCtrl.text.trim(),
        items: _items.map((e) => e.toApiJson()).toList(),
        fotoFakturPath: _fotoPath,
      );
    }

    if (!mounted) return;
    if (result != null) {
      HapticHelper.confirmSuccess();
      context.read<ProdukProvider>().fetchAll();
      context.read<PosProvider>().fetchKatalog();
      context.read<StokProvider>().fetchMutasi();
      context.read<DashboardProvider>().fetchDashboard();
      Navigator.pop(context, true);
    } else {
      HapticHelper.warning();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            prov.errorMessage ?? 'Gagal menyimpan faktur kulakan.',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PembelianProvider>();
    final cs = Theme.of(context).colorScheme;
    final nominalBayar = CurrencyHelper.parseInput(_nominalBayarCtrl.text);
    final sisaHutang = (_grandTotal - nominalBayar).clamp(0, double.infinity);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Faktur Kulakan' : 'Kulakan Supplier Baru',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ResponsiveCenter(
        maxWidth: 860,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
          children: [
            // 1. Informasi Supplier & Faktur
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informasi Supplier',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _supplierCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Supplier / Toko Grosir / Penerbit',
                      prefixIcon: Icon(Icons.store_outlined),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Nama supplier wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _noFakturSuppCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nomor Nota / Faktur Supplier (Opsional)',
                      prefixIcon: Icon(Icons.receipt_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: const Text('Tanggal Pembelian'),
                    subtitle: Text(
                      DateFormat('dd MMMM yyyy', 'id_ID').format(_tanggal),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    trailing: const Icon(Icons.edit_calendar_rounded),
                    onTap: _pickTanggal,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 2. Daftar Barang Kulakan
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Barang Kulakan (${_items.length})',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton.filledTonal(
                            tooltip: 'Scan Barcode Produk',
                            onPressed: _scanProdukBarcode,
                            icon: const Icon(
                              Icons.qr_code_scanner_rounded,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 6),
                          FilledButton.tonalIcon(
                            onPressed: _openProdukPickerSheet,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Tambah'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_items.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(
                          'Belum ada barang dipilih. Tekan "Tambah" atau scan barcode.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  else
                    ..._items.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final it = entry.value;
                      return Column(
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              it.namaProduk,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            subtitle: Text(
                              '${it.jumlah} ${it.satuan} x ${CurrencyHelper.formatRupiah(it.hargaBeli)}  •  Jual: ${CurrencyHelper.formatRupiah(it.hargaJual)}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  CurrencyHelper.formatRupiah(it.subtotal),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: cs.primary,
                                    fontSize: 12.5,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Edit',
                                  onPressed: () => _editDraftItem(idx),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Hapus',
                                  onPressed: () {
                                    setState(() {
                                      _items.removeAt(idx);
                                      _syncNominalBayarIfLunas();
                                    });
                                  },
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: cs.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (idx < _items.length - 1) const Divider(height: 1),
                        ],
                      );
                    }),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Update harga modal & jual produk otomatis',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    value: _updateHargaProduk,
                    onChanged: (v) => setState(() => _updateHargaProduk = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 3. Pembayaran, Ongkir, Diskon & Foto Bukti
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pembayaran & Biaya Tambahan',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _ongkirCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) {
                            setState(() => _syncNominalBayarIfLunas());
                          },
                          decoration: const InputDecoration(
                            labelText: 'Ongkir (Rp)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _diskonCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) {
                            setState(() => _syncNominalBayarIfLunas());
                          },
                          decoration: const InputDecoration(
                            labelText: 'Diskon Grosir (Rp)',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _metode,
                    decoration: const InputDecoration(
                      labelText: 'Metode Pembayaran ke Supplier',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Tunai_Kas',
                        child: Text('Tunai Kas'),
                      ),
                      DropdownMenuItem(
                        value: 'Transfer_Bank',
                        child: Text('Transfer Bank'),
                      ),
                      DropdownMenuItem(
                        value: 'Hutang_Tempo',
                        child: Text('Hutang Tempo Supplier'),
                      ),
                    ],
                    onChanged: (v) {
                      setState(() {
                        _metode = v ?? 'Tunai_Kas';
                        if (_metode == 'Hutang_Tempo') {
                          _nominalBayarCtrl.text = '0';
                        } else {
                          _nominalBayarCtrl.text =
                              _grandTotal.round().toString();
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _nominalBayarCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: _metode == 'Hutang_Tempo'
                          ? 'Uang Muka / DP Dibayar (Rp)'
                          : 'Nominal Dibayarkan (Rp)',
                    ),
                  ),
                  if (_metode == 'Hutang_Tempo') ...[
                    const SizedBox(height: 8),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.event_available_outlined),
                      title: const Text('Tanggal Jatuh Tempo (Opsional)'),
                      subtitle: Text(
                        _jatuhTempo != null
                            ? DateFormat(
                                'dd MMMM yyyy',
                                'id_ID',
                              ).format(_jatuhTempo!)
                            : 'Belum ditentukan',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: _pickJatuhTempo,
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _catatanCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Catatan Pengadaan (Opsional)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickFoto(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_outlined, size: 18),
                          label: const Text('Kamera'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickFoto(ImageSource.gallery),
                          icon: const Icon(
                            Icons.photo_library_outlined,
                            size: 18,
                          ),
                          label: const Text('Galeri'),
                        ),
                      ),
                    ],
                  ),
                  if (_fotoPath != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Bukti faktur: ${_fotoPath!.split(RegExp(r'[\\/]')).last}',
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 4. Ringkasan Grand Total
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _summaryRow('Total Kuantitas', '$_totalQty item'),
                  _summaryRow(
                    'Subtotal Barang',
                    CurrencyHelper.formatRupiah(_subtotalBarang),
                  ),
                  if (_ongkir > 0)
                    _summaryRow('Ongkir', CurrencyHelper.formatRupiah(_ongkir)),
                  if (_diskon > 0)
                    _summaryRow(
                      'Diskon',
                      '-${CurrencyHelper.formatRupiah(_diskon)}',
                    ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Grand Total',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        CurrencyHelper.formatRupiah(_grandTotal),
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          color: cs.primary,
                        ),
                      ),
                    ],
                  ),
                  if (sisaHutang > 0) ...[
                    const SizedBox(height: 6),
                    _summaryRow(
                      'Sisa Hutang Supplier',
                      CurrencyHelper.formatRupiah(sisaHutang),
                      valueColor: const Color(0xFFB45309),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: prov.isSubmitting ? null : _submit,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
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
                    : (_isEdit
                          ? 'Simpan Perubahan Faktur'
                          : 'Simpan Faktur Kulakan'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12.5)),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
